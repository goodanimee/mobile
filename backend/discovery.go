package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"
	"slices"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

const maxStoryFollowUpWaves = 5

//go:embed graphql/home_discovery.graphql
var homeDiscoveryQuery string

//go:embed graphql/following_activities.graphql
var followingActivitiesQuery string

//go:embed graphql/discovery_section_page.graphql
var discoverySectionPageQuery string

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
	if req.AiringAtLesser > 0 {
		variables["airingAtLesser"] = req.AiringAtLesser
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
	if req.StoriesMinCreatedAt > 0 {
		variables["storiesMinCreatedAt"] = req.StoriesMinCreatedAt - 1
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

// GetDiscoverySectionPage fetches a paginated page for a single discovery carousel section.
//
//export GetDiscoverySectionPage
func GetDiscoverySectionPage(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetDiscoverySectionPageResponse{}

	var req pb.GetDiscoverySectionPageRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	page := req.Page
	if page <= 0 {
		page = 1
	}
	perPage := req.PerPage
	if perPage <= 0 {
		perPage = 15
	}

	variables := map[string]any{
		"page":    page,
		"perPage": perPage,
		"isAdult": req.IsAdult,
	}

	switch req.Section {
	case "trending_anime":
		variables["type"] = "ANIME"
		variables["sort"] = []string{"TRENDING_DESC"}
	case "next_season_anime":
		if req.NextSeason == "" || req.NextSeasonYear <= 0 {
			pbResponse.Error = "Must provide nextSeason and nextSeasonYear for next_season_anime"
			return marshalAndReturn(pbResponse, outLen)
		}
		variables["type"] = "ANIME"
		variables["sort"] = []string{"POPULARITY_DESC"}
		variables["season"] = req.NextSeason
		variables["seasonYear"] = req.NextSeasonYear
	case "trending_manga":
		variables["type"] = "MANGA"
		variables["sort"] = []string{"TRENDING_DESC"}
	case "newly_added_anime":
		variables["type"] = "ANIME"
		variables["sort"] = []string{"ID_DESC"}
	case "newly_added_manga":
		variables["type"] = "MANGA"
		variables["sort"] = []string{"ID_DESC"}
	default:
		pbResponse.Error = "unsupported discovery section"
		return marshalAndReturn(pbResponse, outLen)
	}

	data, err := executeGraphQL[models.DiscoverySectionPageDTO](tk, discoverySectionPageQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse = data.ToProto()
	return marshalAndReturn(pbResponse, outLen)
}

func fetchAdditionalWeekStories(
	token string,
	firstPage []models.UserActivityDTO,
	hasNextPage bool,
	minCreatedAt int32,
) []models.UserActivityDTO {
	return fetchAdditionalWeekStoriesWithFetcher(
		firstPage,
		hasNextPage,
		minCreatedAt,
		hasBackgroundRateLimitBudget,
		func(createdAtGreater int32, excludeUserIds []int32) (*models.FollowingActivitiesBatchDTO, error) {
			variables := map[string]any{
				"createdAtGreater": createdAtGreater,
			}
			if len(excludeUserIds) > 0 {
				variables["excludeUserIds"] = excludeUserIds
			}
			return executeGraphQL[models.FollowingActivitiesBatchDTO](token, followingActivitiesQuery, variables)
		},
	)
}

func fetchAdditionalWeekStoriesWithFetcher(
	firstPage []models.UserActivityDTO,
	hasNextPage bool,
	minCreatedAt int32,
	hasBudget func() bool,
	fetcher func(createdAtGreater int32, excludeUserIds []int32) (*models.FollowingActivitiesBatchDTO, error),
) []models.UserActivityDTO {
	if !hasNextPage || minCreatedAt <= 0 || len(firstPage) == 0 {
		return nil
	}

	oldest := firstPage[len(firstPage)-1]
	if oldest.CreatedAt < minCreatedAt {
		return nil
	}

	seenUsers := make(map[int32]struct{}, len(firstPage))
	for i := range firstPage {
		if firstPage[i].User != nil && firstPage[i].User.ID > 0 {
			seenUsers[firstPage[i].User.ID] = struct{}{}
		}
	}

	createdAtGreater := minCreatedAt - 1
	var extra []models.UserActivityDTO
	for wave := 0; wave < maxStoryFollowUpWaves; wave++ {
		if hasBudget != nil && !hasBudget() {
			break
		}

		excludeUserIds := sortedMapKeys(seenUsers)
		batch, err := fetcher(createdAtGreater, excludeUserIds)
		if err != nil {
			break
		}

		activities := batch.Activities()
		if len(activities) == 0 {
			break
		}

		extra = append(extra, activities...)
		addedNewUser := false
		for i := range activities {
			if activities[i].User != nil && activities[i].User.ID > 0 {
				uid := activities[i].User.ID
				if _, exists := seenUsers[uid]; !exists {
					seenUsers[uid] = struct{}{}
					addedNewUser = true
				}
			}
		}

		if !batch.HasMorePages() || !addedNewUser {
			break
		}
	}
	return extra
}

func sortedMapKeys(m map[int32]struct{}) []int32 {
	if len(m) == 0 {
		return nil
	}
	keys := make([]int32, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	slices.Sort(keys)
	return keys
}
