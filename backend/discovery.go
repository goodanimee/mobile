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

//go:embed graphql/home_discovery.graphql
var homeDiscoveryQuery string

//go:embed graphql/following_activities.graphql
var followingActivitiesQuery string

// GetHomeDiscovery fetches the home discovery feed and followed user stories.
//
//export GetHomeDiscovery
func GetHomeDiscovery(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetHomeDiscoveryResponse{}

	var req pb.GetHomeDiscoveryRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"isAdult":       req.IsAdult,
		"includeAiring": len(req.AiringMediaIds) > 0,
	}
	if req.AiringAtGreater > 0 {
		variables["airingAtGreater"] = req.AiringAtGreater
	}
	if len(req.AiringMediaIds) > 0 {
		variables["airingMediaIds"] = req.AiringMediaIds
	}
	if req.NextSeason != "" {
		variables["nextSeason"] = req.NextSeason
	}
	if req.NextSeasonYear > 0 {
		variables["nextSeasonYear"] = req.NextSeasonYear
	}

	data, err := executeGraphQL[models.HomeDiscoveryDTO](tk, homeDiscoveryQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	extraStories := fetchAdditionalWeekStories(
		tk,
		data.Stories.Activities,
		data.Stories.PageInfo.HasNextPage,
		req.StoriesMinCreatedAt,
	)

	pbResponse = data.ToProto(extraStories)
	return marshalAndReturn(pbResponse, outLen)
}

func fetchAdditionalWeekStories(
	token string,
	firstPage []models.UserActivityDTO,
	hasNextPage bool,
	minCreatedAt int32,
) []models.UserActivityDTO {
	if !hasNextPage || minCreatedAt <= 0 || len(firstPage) == 0 {
		return nil
	}

	oldest := firstPage[len(firstPage)-1]
	if oldest.CreatedAt < minCreatedAt {
		return nil
	}

	var extra []models.UserActivityDTO
	for page := int32(2); page <= 5; page++ {
		variables := map[string]any{
			"page":             page,
			"perPage":          50,
			"createdAtGreater": minCreatedAt - 1,
		}
		pageData, err := executeGraphQL[models.UserActivitiesPageDTO](token, followingActivitiesQuery, variables)
		if err != nil || len(pageData.Page.Activities) == 0 {
			break
		}
		extra = append(extra, pageData.Page.Activities...)
		if !pageData.Page.PageInfo.HasNextPage {
			break
		}
	}
	return extra
}
