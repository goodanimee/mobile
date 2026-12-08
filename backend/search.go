package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

//go:embed graphql/media_search.graphql
var mediaSearchQuery string

type mediaSearchDTO struct {
	Page models.MediaPageDTO `json:"Page"`
}

func setIntRangeFilter(vars map[string]any, min, max, exact *int32, keyMin, keyMax, keyExact string, multiplier int32) {
	if min != nil && max != nil {
		if *min < *max {
			vars[keyMin] = (*min)*multiplier - 1
			vars[keyMax] = (*max)*multiplier + 1
		} else {
			vars[keyExact] = (*min) * multiplier
		}
	} else if min != nil {
		vars[keyMin] = (*min)*multiplier - 1
	} else if max != nil {
		vars[keyMax] = (*max)*multiplier + 1
	} else if exact != nil {
		vars[keyExact] = (*exact) * multiplier
	}
}

func buildEntitySearchVars(page int32, query *string, isBirthday *bool, sort []string) map[string]any {
	variables := map[string]any{
		"page": page,
	}
	if query != nil && *query != "" {
		variables["query"] = *query
	}
	setPtr(variables, "isBirthday", isBirthday)
	if len(sort) > 0 {
		variables["sort"] = []string{sort[0]}
	}
	return variables
}

func fetchEntitySearch[Req any, Resp any, DTO any, PReq protoPointer[Req], PResp protoPointer[Resp]](
	reqPtr *C.uint8_t,
	reqLen C.int,
	token *C.char,
	outLen *C.int,
	query string,
	varsFn func(PReq) map[string]any,
	mapResp func(*DTO, PResp),
) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req PReq, resp PResp) error {
		data, err := executeGraphQL[DTO](tk, query, varsFn(req))
		if err != nil {
			return err
		}
		mapResp(data, resp)
		return nil
	})
}

// FetchMediaSearch searches for media on AniList.
//
//export FetchMediaSearch
func FetchMediaSearch(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchMediaSearchRequest, resp *pb.FetchMediaSearchResponse) error {
		variables := map[string]any{
			"page": req.Page,
		}
		if req.Query != nil && *req.Query != "" {
			variables["query"] = *req.Query
		}
		setPtr(variables, "type", req.Type)
		setPtr(variables, "format", req.Format)
		setPtr(variables, "formatNot", req.FormatNot)
		setSlice(variables, "formatIn", req.FormatIn)
		setSlice(variables, "formatNotIn", req.FormatNotIn)
		setPtr(variables, "status", req.Status)
		setPtr(variables, "onList", req.OnList)

		setIntRangeFilter(variables, req.MinAverageScore, req.MaxAverageScore, req.AverageScore, "minAverageScore", "maxAverageScore", "averageScore", 10)

		setPtr(variables, "season", req.Season)
		if req.MinStartDate != nil || req.MaxStartDate != nil {
			if req.MinStartDate != nil {
				variables["minStartDate"] = (*req.MinStartDate-1)*10000 + 1231
			}
			if req.MaxStartDate != nil {
				variables["maxStartDate"] = (*req.MaxStartDate+1)*10000 + 101
			}
		} else if req.StartDate != nil {
			if req.Season != nil {
				variables["seasonYear"] = *req.StartDate
			} else {
				variables["minStartDate"] = (*req.StartDate-1)*10000 + 1231
				variables["maxStartDate"] = (*req.StartDate+1)*10000 + 101
			}
		}

		setIntRangeFilter(variables, req.MinEpisodes, req.MaxEpisodes, req.Episodes, "minEpisodes", "maxEpisodes", "episodes", 1)
		setIntRangeFilter(variables, req.MinDuration, req.MaxDuration, req.Duration, "minDuration", "maxDuration", "duration", 1)
		setIntRangeFilter(variables, req.MinChapters, req.MaxChapters, req.Chapters, "minChapters", "maxChapters", "chapters", 1)
		setIntRangeFilter(variables, req.MinVolumes, req.MaxVolumes, req.Volumes, "minVolumes", "maxVolumes", "volumes", 1)

		setPtr(variables, "isAdult", req.IsAdult)
		setSlice(variables, "genreIn", req.GenreIn)
		setSlice(variables, "genreNotIn", req.GenreNotIn)
		setSlice(variables, "tagIn", req.TagIn)
		setSlice(variables, "tagNotIn", req.TagNotIn)
		if req.MinimumTagRank != nil && (len(req.TagIn) > 0 || len(req.TagNotIn) > 0) {
			variables["minimumTagRank"] = *req.MinimumTagRank
		}
		setSlice(variables, "sort", req.Sort)

		data, err := executeGraphQL[mediaSearchDTO](tk, mediaSearchQuery, variables)
		if err != nil {
			return err
		}
		resp.Media = models.MapProto(data.Page.Media, (*models.MediaMin).ToProto)
		resp.PageInfo = data.Page.PageInfo.ToProto()
		return nil
	})
}

//go:embed graphql/studio_search.graphql
var studioSearchQuery string

// FetchStudioSearch searches for studios on AniList.
//
//export FetchStudioSearch
func FetchStudioSearch(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchEntitySearch(
		reqPtr, reqLen, token, outLen, studioSearchQuery,
		func(req *pb.FetchStudioSearchRequest) map[string]any {
			return buildEntitySearchVars(req.Page, req.Query, nil, req.Sort)
		},
		func(data *models.StudioSearchDTO, resp *pb.FetchStudioSearchResponse) {
			resp.Studios = models.MapPtrProto(data.Page.Studios, (*models.Studio).ToProto)
			resp.PageInfo = data.Page.PageInfo.ToProto()
		},
	)
}

//go:embed graphql/character_search.graphql
var characterSearchQuery string

// FetchCharacterSearch searches for characters on AniList.
//
//export FetchCharacterSearch
func FetchCharacterSearch(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchEntitySearch(
		reqPtr, reqLen, token, outLen, characterSearchQuery,
		func(req *pb.FetchCharacterSearchRequest) map[string]any {
			return buildEntitySearchVars(req.Page, req.Query, req.IsBirthday, req.Sort)
		},
		func(data *models.CharacterSearchDTO, resp *pb.FetchCharacterSearchResponse) {
			resp.Characters = models.MapPtrProto(data.Page.Characters, (*models.Character).ToProto)
			resp.PageInfo = data.Page.PageInfo.ToProto()
		},
	)
}

//go:embed graphql/staff_search.graphql
var staffSearchQuery string

// FetchStaffSearch searches for staff on AniList.
//
//export FetchStaffSearch
func FetchStaffSearch(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchEntitySearch(
		reqPtr, reqLen, token, outLen, staffSearchQuery,
		func(req *pb.FetchStaffSearchRequest) map[string]any {
			return buildEntitySearchVars(req.Page, req.Query, req.IsBirthday, req.Sort)
		},
		func(data *models.StaffSearchDTO, resp *pb.FetchStaffSearchResponse) {
			resp.Staff = models.MapPtrProto(data.Page.Staff, (*models.Staff).ToProto)
			resp.PageInfo = data.Page.PageInfo.ToProto()
		},
	)
}

//go:embed graphql/user_search.graphql
var userSearchQuery string

// FetchUserSearch searches for users on AniList.
//
//export FetchUserSearch
func FetchUserSearch(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchEntitySearch(
		reqPtr, reqLen, token, outLen, userSearchQuery,
		func(req *pb.FetchUserSearchRequest) map[string]any {
			return buildEntitySearchVars(req.Page, req.Query, nil, req.Sort)
		},
		func(data *models.UserSearchDTO, resp *pb.FetchUserSearchResponse) {
			resp.Users = models.MapPtrProto(data.Page.Users, (*models.SocialUserDTO).ToProto)
			resp.PageInfo = data.Page.PageInfo.ToProto()
		},
	)
}
