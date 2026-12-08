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

//go:embed graphql/studio_details.graphql
var studioDetailsQuery string

//go:embed graphql/toggle_favourite_studio.graphql
var toggleFavouriteStudioMutation string

// FetchStudioDetails fetches details of a studio by its ID.
//
//export FetchStudioDetails
func FetchStudioDetails(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchStudioDetailsRequest, resp *pb.FetchStudioDetailsResponse) error {
		variables := map[string]any{
			"studioId": req.StudioId,
			"page":     req.Page,
		}
		data, err := executeGraphQL[models.StudioDTO](tk, studioDetailsQuery, variables)
		if err != nil {
			return err
		}
		resp.Studio = data.Studio.ToProto()
		return nil
	})
}

// ToggleFavouriteStudio toggles the favourite status of a studio on AniList.
//
//export ToggleFavouriteStudio
func ToggleFavouriteStudio(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return toggleEntityFavourite(
		reqPtr, reqLen, token, outLen,
		toggleFavouriteStudioMutation, "studioId",
		func(req *pb.ToggleFavouriteStudioRequest) int32 { return req.StudioId },
		func(resp *pb.ToggleFavouriteStudioResponse, id int32) { resp.StudioId = id },
	)
}
