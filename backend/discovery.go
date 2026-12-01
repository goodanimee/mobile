package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"
	"fmt"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

//go:embed graphql/home_discovery.graphql
var homeDiscoveryQuery string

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

	variables := buildHomeDiscoveryVariables(&req)

	data, err := executeGraphQL[models.HomeDiscoveryDTO](tk, homeDiscoveryQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse = data.ToProto(req.IsAdult)
	return marshalAndReturn(pbResponse, outLen)
}

func buildHomeDiscoveryVariables(req *pb.GetHomeDiscoveryRequest) map[string]any {
	if req == nil {
		req = &pb.GetHomeDiscoveryRequest{}
	}

	variables := map[string]any{
		"isAdult":                req.IsAdult,
		"includeAiring":          len(req.AiringMediaIds) > 0,
		"includeRecommendations": req.ViewerId > 0,
	}
	if req.ViewerId > 0 {
		variables["viewerId"] = req.ViewerId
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
	if req.CurrentSeason != "" {
		variables["currentSeason"] = req.CurrentSeason
	}
	if req.CurrentSeasonYear > 0 {
		variables["currentSeasonYear"] = req.CurrentSeasonYear
	}
	if req.NextSeason != "" {
		variables["nextSeason"] = req.NextSeason
	}
	if req.NextSeasonYear > 0 {
		variables["nextSeasonYear"] = req.NextSeasonYear
	}
	if req.MangaStartDateGreater > 0 {
		variables["mangaStartDateGreater"] = req.MangaStartDateGreater
	}
	if req.MangaStartDateLesser > 0 {
		variables["mangaStartDateLesser"] = req.MangaStartDateLesser
	}
	if req.MangaEndDateGreater > 0 {
		variables["mangaEndDateGreater"] = req.MangaEndDateGreater
	}
	if req.StoriesMinCreatedAt > 0 {
		variables["storiesMinCreatedAt"] = req.StoriesMinCreatedAt - 1
	}
	return variables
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

	variables, err := buildDiscoverySectionPageVariables(&req)
	if err != nil {
		pbResponse.Error = err.Error()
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

func buildDiscoverySectionPageVariables(req *pb.GetDiscoverySectionPageRequest) (map[string]any, error) {
	if req == nil {
		req = &pb.GetDiscoverySectionPageRequest{}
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
	case "current_season_anime":
		if req.CurrentSeason == "" || req.CurrentSeasonYear <= 0 {
			return nil, fmt.Errorf("Must provide currentSeason and currentSeasonYear for current_season_anime")
		}
		variables["type"] = "ANIME"
		variables["sort"] = []string{"TRENDING_DESC"}
		variables["season"] = req.CurrentSeason
		variables["seasonYear"] = req.CurrentSeasonYear
	case "trending_anime":
		variables["type"] = "ANIME"
		variables["sort"] = []string{"TRENDING_DESC"}
	case "next_season_anime":
		if req.NextSeason == "" || req.NextSeasonYear <= 0 {
			return nil, fmt.Errorf("Must provide nextSeason and nextSeasonYear for next_season_anime")
		}
		variables["type"] = "ANIME"
		variables["sort"] = []string{"POPULARITY_DESC"}
		variables["season"] = req.NextSeason
		variables["seasonYear"] = req.NextSeasonYear
	case "trending_manga":
		variables["type"] = "MANGA"
		variables["sort"] = []string{"TRENDING_DESC"}
	case "new_this_year_manga":
		if req.StartDateGreater <= 0 || req.StartDateLesser <= 0 {
			return nil, fmt.Errorf("Must provide startDateGreater and startDateLesser for new_this_year_manga")
		}
		variables["type"] = "MANGA"
		variables["sort"] = []string{"POPULARITY_DESC"}
		variables["startDateGreater"] = req.StartDateGreater
		variables["startDateLesser"] = req.StartDateLesser
	case "recently_finished_manga":
		if req.EndDateGreater <= 0 {
			return nil, fmt.Errorf("Must provide endDateGreater for recently_finished_manga")
		}
		variables["type"] = "MANGA"
		variables["status"] = "FINISHED"
		variables["sort"] = []string{"END_DATE_DESC"}
		variables["endDateGreater"] = req.EndDateGreater
	case "newly_added_anime":
		variables["type"] = "ANIME"
		variables["sort"] = []string{"ID_DESC"}
	case "newly_added_manga":
		variables["type"] = "MANGA"
		variables["sort"] = []string{"ID_DESC"}
	default:
		return nil, fmt.Errorf("unsupported discovery section")
	}

	return variables, nil
}
