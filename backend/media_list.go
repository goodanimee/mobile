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

//go:embed graphql/media_list.graphql
var mediaListQuery string

//go:embed graphql/save_media_list_entry.graphql
var saveMediaListEntryMutation string

//go:embed graphql/delete_list_entry.graphql
var deleteMediaListEntryMutation string

//go:embed graphql/update_anime_custom_lists.graphql
var updateAnimeCustomListsMutation string

//go:embed graphql/update_manga_custom_lists.graphql
var updateMangaCustomListsMutation string

// FetchMediaList returns authenticated user's media (ANIME or MANGA) list.
//
//export FetchMediaList
func FetchMediaList(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchMediaListRequest, resp *pb.FetchMediaListResponse) error {
		sort := req.Sort
		if len(sort) == 0 {
			sort = []string{"SCORE_DESC"}
		}
		variables := map[string]any{
			"userId": req.UserId,
			"type":   req.Type,
			"sort":   sort,
		}
		data, err := executeGraphQL[models.MediaListDTO](tk, mediaListQuery, variables)
		if err != nil {
			return err
		}
		resp.Collection = data.MediaListCollection.ToProto()
		return nil
	})
}

// SaveMediaListEntry updates anime list entry on AniList
//
//export SaveMediaListEntry
func SaveMediaListEntry(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.SaveMediaListEntryRequest, resp *pb.SaveMediaListEntryResponse) error {
		variables := map[string]any{"mediaId": req.MediaId}
		setPtr(variables, "progress", req.Progress)
		setPtr(variables, "status", req.Status)
		setPtr(variables, "score", req.Score)
		setPtr(variables, "startedAt", req.StartedAt)
		setPtr(variables, "completedAt", req.CompletedAt)
		setPtr(variables, "progressVolumes", req.ProgressVolumes)
		setPtr(variables, "repeat", req.Repeat)
		setPtr(variables, "private", req.Private)
		setPtr(variables, "hiddenFromStatusLists", req.HiddenFromStatusLists)
		setPtr(variables, "notes", req.Notes)
		if req.CustomLists != nil {
			lists := req.CustomLists.CustomLists
			if lists == nil {
				lists = []string{}
			}
			variables["customLists"] = lists
		}

		data, err := executeGraphQL[models.SaveMediaListEntryDTO](tk, saveMediaListEntryMutation, variables)
		if err != nil {
			return err
		}
		resp.Entry = data.SaveMediaListEntry.ToProto()
		return nil
	})
}

// DeleteMediaListEntry deletes a list entry on AniList
//
//export DeleteMediaListEntry
func DeleteMediaListEntry(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.DeleteMediaListEntryRequest, resp *pb.DeleteMediaListEntryResponse) error {
		variables := map[string]any{"mediaListEntryId": req.GetEntryId()}
		data, err := executeGraphQL[models.DeleteMediaListEntryDTO](tk, deleteMediaListEntryMutation, variables)
		if err != nil {
			return err
		}
		resp.EntryId = req.GetEntryId()
		resp.Deleted = data.DeleteMediaListEntry.Deleted
		return nil
	})
}

// UpdateCustomLists updates custom lists on AniList
//
//export UpdateCustomLists
func UpdateCustomLists(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.UpdateCustomListsRequest, resp *pb.UpdateCustomListsResponse) error {
		lists := req.CustomLists
		if lists == nil {
			lists = []string{}
		}
		variables := map[string]any{
			"customLists": lists,
		}
		mutation := updateAnimeCustomListsMutation
		if req.MediaType == "MANGA" {
			mutation = updateMangaCustomListsMutation
		}
		data, err := executeGraphQL[models.UpdateUserDTO](tk, mutation, variables)
		if err != nil {
			return err
		}
		if data.UpdateUser.MediaListOptions != nil {
			if data.UpdateUser.MediaListOptions.AnimeList != nil {
				resp.AnimeCustomLists = data.UpdateUser.MediaListOptions.AnimeList.CustomLists
			}
			if data.UpdateUser.MediaListOptions.MangaList != nil {
				resp.MangaCustomLists = data.UpdateUser.MediaListOptions.MangaList.CustomLists
			}
		}
		return nil
	})
}
