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
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetHomeDiscoveryRequest, resp *pb.GetHomeDiscoveryResponse) error {
		data, err := executeGraphQL[models.HomeDiscoveryDTO](tk, homeDiscoveryQuery, buildHomeDiscoveryVariables(req))
		if err != nil {
			return err
		}
		data.WriteProto(resp, req.IsAdult)
		return nil
	})
}

func buildHomeDiscoveryVariables(req *pb.GetHomeDiscoveryRequest) map[string]any {
	if req == nil {
		req = &pb.GetHomeDiscoveryRequest{}
	}

	want := func(section string) bool {
		if len(req.Sections) == 0 {
			return true
		}
		for _, s := range req.Sections {
			if s == section {
				return true
			}
		}
		return false
	}

	includeStories := want("stories")
	includeAiring := want("airing_soon") && len(req.AiringMediaIds) > 0
	includeCurrentSeasonAnime := want("current_season_anime")
	includeTrendingAnime := want("trending_anime")
	includeTrendingManga := want("trending_manga")
	includeNextSeasonAnime := want("next_season_anime")
	includeNewThisYearManga := want("new_this_year_manga")
	includeRecentlyFinishedManga := want("recently_finished_manga")
	includeNewlyAddedAnime := want("newly_added_anime")
	includeNewlyAddedManga := want("newly_added_manga")
	includeRecommendedAnime := want("recommended_anime") && req.ViewerId > 0
	includeRecommendedManga := want("recommended_manga") && req.ViewerId > 0
	includeViewerFavourites := includeRecommendedAnime || includeRecommendedManga

	variables := map[string]any{
		"includeStories":               includeStories,
		"includeAiring":                includeAiring,
		"includeCurrentSeasonAnime":    includeCurrentSeasonAnime,
		"includeTrendingAnime":         includeTrendingAnime,
		"includeTrendingManga":         includeTrendingManga,
		"includeNextSeasonAnime":       includeNextSeasonAnime,
		"includeNewThisYearManga":      includeNewThisYearManga,
		"includeRecentlyFinishedManga": includeRecentlyFinishedManga,
		"includeNewlyAddedAnime":       includeNewlyAddedAnime,
		"includeNewlyAddedManga":       includeNewlyAddedManga,
		"includeViewerFavourites":      includeViewerFavourites,
		"includeRecommendedAnime":      includeRecommendedAnime,
		"includeRecommendedManga":      includeRecommendedManga,
	}
	if !req.IsAdult {
		variables["isAdult"] = false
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
	setSlice(variables, "airingMediaIds", req.AiringMediaIds)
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
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetDiscoverySectionPageRequest, resp *pb.GetDiscoverySectionPageResponse) error {
		variables, err := buildDiscoverySectionPageVariables(req)
		if err != nil {
			return err
		}
		data, err := executeGraphQL[models.DiscoverySectionPageDTO](tk, discoverySectionPageQuery, variables)
		if err != nil {
			return err
		}
		data.WriteProto(resp)
		return nil
	})
}

func buildDiscoverySectionPageVariables(req *pb.GetDiscoverySectionPageRequest) (map[string]any, error) {
	if req == nil {
		req = &pb.GetDiscoverySectionPageRequest{}
	}

	page, perPage := normalizePagination(req.Page, req.PerPage, 15, 0)
	variables := map[string]any{
		"page":    page,
		"perPage": perPage,
	}
	if !req.IsAdult {
		variables["isAdult"] = false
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
