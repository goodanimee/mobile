package models

import (
	"fmt"
	"strings"

	pb "goodanime-backend/proto"
)

const (
	maxPreviewBatchWeight  = 50
	maxPreviewBatchAliases = 12
	previewUserFields      = `id name avatar { large medium } statistics { anime { count } manga { count } }`
)

type previewAliasSpec struct {
	alias   string
	varName string
	varDecl string
	varVal  any
	body    string
	weight  int
}

// PreviewGraphQLBatch holds a single coalesced GraphQL query and its variables.
type PreviewGraphQLBatch struct {
	Query     string
	Variables map[string]any
	Aliases   []string
}

// PreviewAliasPageDTO represents a single aliased Page result inside a bulk preview response.
type PreviewAliasPageDTO struct {
	Media      []*MediaMin    `json:"media"`
	Characters []*Character   `json:"characters"`
	Staff      []*Staff       `json:"staff"`
	Studios    []*Studio      `json:"studios"`
	Users      []*UserProfile `json:"users"`
}

func dedupePositiveInts(ids []int32) []int32 {
	seen := make(map[int32]struct{}, len(ids))
	out := make([]int32, 0, len(ids))
	for _, id := range ids {
		if id <= 0 {
			continue
		}
		if _, ok := seen[id]; ok {
			continue
		}
		seen[id] = struct{}{}
		out = append(out, id)
	}
	return out
}

func dedupeUsernames(names []string) []string {
	seen := make(map[string]struct{}, len(names))
	out := make([]string, 0, len(names))
	for _, raw := range names {
		trimmed := strings.TrimSpace(raw)
		if trimmed == "" {
			continue
		}
		key := strings.ToLower(trimmed)
		if _, ok := seen[key]; ok {
			continue
		}
		seen[key] = struct{}{}
		out = append(out, trimmed)
	}
	return out
}

func chunkInts(ids []int32, size int) [][]int32 {
	if len(ids) == 0 {
		return nil
	}
	var chunks [][]int32
	for start := 0; start < len(ids); start += size {
		end := start + size
		if end > len(ids) {
			end = len(ids)
		}
		chunks = append(chunks, ids[start:end])
	}
	return chunks
}

func appendPreviewChunkSpecs(specs *[]previewAliasSpec, ids []int32, prefix, field, selection string) {
	for idx, chunk := range chunkInts(dedupePositiveInts(ids), maxPreviewBatchWeight) {
		alias := fmt.Sprintf("%s%d", prefix, idx)
		*specs = append(*specs, previewAliasSpec{
			alias:   alias,
			varName: alias,
			varDecl: fmt.Sprintf("$%s: [Int]", alias),
			varVal:  chunk,
			weight:  len(chunk),
			body:    fmt.Sprintf(`%s: Page(page: 1, perPage: %d) { %s(id_in: $%s) { %s } }`, alias, len(chunk), field, alias, selection),
		})
	}
}

func appendPreviewUserSpecs[T any](specs *[]previewAliasSpec, items []T, prefix, varType, filterArg string) {
	for idx, val := range items {
		alias := fmt.Sprintf("%s%d", prefix, idx)
		*specs = append(*specs, previewAliasSpec{
			alias:   alias,
			varName: alias,
			varDecl: fmt.Sprintf("$%s: %s", alias, varType),
			varVal:  val,
			weight:  2,
			body:    fmt.Sprintf(`%s: Page(page: 1, perPage: 1) { users(%s: $%s) { %s } }`, alias, filterArg, alias, previewUserFields),
		})
	}
}

// BuildPreviewBatches constructs minimal aliased GraphQL queries for resolving entity previews.
func BuildPreviewBatches(req *pb.ResolveAnilistPreviewsRequest) []PreviewGraphQLBatch {
	if req == nil {
		return nil
	}

	var specs []previewAliasSpec
	appendPreviewChunkSpecs(&specs, req.MediaIds, "m", "media", `id type format episodes chapters averageScore coverImage { medium large extraLarge color } title { english native romaji userPreferred }`)
	appendPreviewChunkSpecs(&specs, req.CharacterIds, "c", "characters", `id favourites name { first middle last full native userPreferred } image { large medium }`)
	appendPreviewChunkSpecs(&specs, req.StaffIds, "s", "staff", `id favourites primaryOccupations name { first middle last full native userPreferred } image { large medium }`)
	appendPreviewChunkSpecs(&specs, req.StudioIds, "st", "studios", `id name favourites`)
	appendPreviewUserSpecs(&specs, dedupePositiveInts(req.UserIds), "uid", "Int", "id")
	appendPreviewUserSpecs(&specs, dedupeUsernames(req.Usernames), "un", "String", "name")

	if len(specs) == 0 {
		return nil
	}

	var batches []PreviewGraphQLBatch
	var curSpecs []previewAliasSpec
	curWeight := 0

	flush := func() {
		if len(curSpecs) == 0 {
			return
		}
		var decls []string
		var bodies []string
		var aliases []string
		vars := make(map[string]any, len(curSpecs))
		for _, sp := range curSpecs {
			decls = append(decls, sp.varDecl)
			bodies = append(bodies, "  "+sp.body)
			aliases = append(aliases, sp.alias)
			vars[sp.varName] = sp.varVal
		}
		query := fmt.Sprintf(
			"query ResolveAnilistPreviews(%s) {\n%s\n}",
			strings.Join(decls, ", "),
			strings.Join(bodies, "\n"),
		)
		batches = append(batches, PreviewGraphQLBatch{
			Query:     query,
			Variables: vars,
			Aliases:   aliases,
		})
		curSpecs = nil
		curWeight = 0
	}

	for _, sp := range specs {
		if len(curSpecs) > 0 && (curWeight+sp.weight > maxPreviewBatchWeight || len(curSpecs) >= maxPreviewBatchAliases) {
			flush()
		}
		curSpecs = append(curSpecs, sp)
		curWeight += sp.weight
	}
	flush()

	return batches
}

func seedSeenIDs[P any](items []*P, idFn func(*P) (int32, bool)) map[int32]struct{} {
	seen := make(map[int32]struct{}, len(items))
	for _, item := range items {
		if item == nil {
			continue
		}
		if id, ok := idFn(item); ok {
			seen[id] = struct{}{}
		}
	}
	return seen
}

func appendUniquePreview[D any, P any](
	dst []*P,
	src []*D,
	seen map[int32]struct{},
	idFn func(*D) int32,
	toProto func(*D) *P,
) []*P {
	for _, item := range src {
		if item == nil {
			continue
		}
		id := idFn(item)
		if id <= 0 {
			continue
		}
		if _, exists := seen[id]; exists {
			continue
		}
		seen[id] = struct{}{}
		if pbItem := toProto(item); pbItem != nil {
			dst = append(dst, pbItem)
		}
	}
	return dst
}

// MergePreviewBatchData decodes aliased Page results into dst while deduplicating by entity ID.
func MergePreviewBatchData(
	aliases []string,
	pages map[string]PreviewAliasPageDTO,
	dst *pb.ResolveAnilistPreviewsResponse,
) {
	if dst == nil || len(pages) == 0 {
		return
	}

	seenMedia := seedSeenIDs(dst.Media, func(m *pb.MediaMin) (int32, bool) { return m.Id, true })
	seenChars := seedSeenIDs(dst.Characters, func(c *pb.Character) (int32, bool) {
		if c.Id == nil {
			return 0, false
		}
		return *c.Id, true
	})
	seenStaff := seedSeenIDs(dst.Staff, func(s *pb.Staff) (int32, bool) { return s.Id, true })
	seenStudios := seedSeenIDs(dst.Studios, func(st *pb.Studio) (int32, bool) { return st.Id, true })
	seenUsers := seedSeenIDs(dst.Users, func(u *pb.UserProfile) (int32, bool) { return u.Id, true })

	for _, alias := range aliases {
		page, ok := pages[alias]
		if !ok {
			continue
		}
		dst.Media = appendUniquePreview(dst.Media, page.Media, seenMedia, func(m *MediaMin) int32 { return m.ID }, (*MediaMin).ToProto)
		dst.Characters = appendUniquePreview(dst.Characters, page.Characters, seenChars, func(c *Character) int32 { return c.ID }, (*Character).ToProto)
		dst.Staff = appendUniquePreview(dst.Staff, page.Staff, seenStaff, func(s *Staff) int32 { return s.ID }, (*Staff).ToProto)
		dst.Studios = appendUniquePreview(dst.Studios, page.Studios, seenStudios, func(st *Studio) int32 { return st.ID }, (*Studio).ToProto)
		dst.Users = appendUniquePreview(dst.Users, page.Users, seenUsers, func(u *UserProfile) int32 { return u.ID }, (*UserProfile).ToProto)
	}
}
