package main

import (
	"slices"
	"testing"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

func makeTestActivity(id int32, userID int32, createdAt int32) models.UserActivityDTO {
	var user *models.UserActivityUserDTO
	if userID > 0 {
		user = &models.UserActivityUserDTO{ID: userID}
	}
	return models.UserActivityDTO{
		ID:        id,
		CreatedAt: createdAt,
		User:      user,
	}
}

func TestFetchAdditionalWeekStoriesCapsAtFiveWavesAndSortsExcludedUsers(t *testing.T) {
	firstPage := []models.UserActivityDTO{
		makeTestActivity(1, 30, 2000),
		makeTestActivity(2, 10, 1950),
		makeTestActivity(3, 20, 1900),
	}

	var recordedExcludes [][]int32
	var recordedMin []int32

	extra := fetchAdditionalWeekStoriesWithFetcher(
		firstPage,
		true,
		1000,
		func() bool { return true },
		func(createdAtGreater int32, excludeUserIds []int32) (*models.FollowingActivitiesBatchDTO, error) {
			wave := len(recordedExcludes) + 1
			recordedMin = append(recordedMin, createdAtGreater)
			copied := slices.Clone(excludeUserIds)
			recordedExcludes = append(recordedExcludes, copied)

			newUserBase := int32(wave * 100)
			return &models.FollowingActivitiesBatchDTO{
				P1: models.FollowingActivitiesPageDTO{
					PageInfo:   models.PageInfo{CurrentPage: 1, HasNextPage: true},
					Activities: []models.UserActivityDTO{makeTestActivity(int32(wave*10+1), newUserBase+2, 1800)},
				},
				P2: models.FollowingActivitiesPageDTO{
					PageInfo:   models.PageInfo{CurrentPage: 2, HasNextPage: true},
					Activities: []models.UserActivityDTO{makeTestActivity(int32(wave*10+2), newUserBase+1, 1750)},
				},
				P3: models.FollowingActivitiesPageDTO{
					PageInfo:   models.PageInfo{CurrentPage: 3, HasNextPage: true},
					Activities: []models.UserActivityDTO{makeTestActivity(int32(wave*10+3), newUserBase+3, 1700)},
				},
			}, nil
		},
	)

	if len(recordedExcludes) != maxStoryFollowUpWaves {
		t.Fatalf("expected %d waves, got %d", maxStoryFollowUpWaves, len(recordedExcludes))
	}
	if len(extra) != 15 {
		t.Fatalf("expected 15 extra activities across 5 waves, got %d", len(extra))
	}
	for i, minVal := range recordedMin {
		if minVal != 999 {
			t.Fatalf("wave %d expected createdAtGreater 999, got %d", i, minVal)
		}
	}

	expectedWave1 := []int32{10, 20, 30}
	if !slices.Equal(recordedExcludes[0], expectedWave1) {
		t.Fatalf("wave 1 excludeUserIds = %v, want %v", recordedExcludes[0], expectedWave1)
	}
	expectedWave2 := []int32{10, 20, 30, 101, 102, 103}
	if !slices.Equal(recordedExcludes[1], expectedWave2) {
		t.Fatalf("wave 2 excludeUserIds = %v, want %v", recordedExcludes[1], expectedWave2)
	}
}

func TestFetchAdditionalWeekStoriesStopsEarlyWhenNoMorePagesOrEmpty(t *testing.T) {
	firstPage := []models.UserActivityDTO{
		makeTestActivity(1, 5, 1500),
	}

	waves := 0
	extra := fetchAdditionalWeekStoriesWithFetcher(
		firstPage,
		true,
		1000,
		func() bool { return true },
		func(createdAtGreater int32, excludeUserIds []int32) (*models.FollowingActivitiesBatchDTO, error) {
			waves++
			if waves == 1 {
				return &models.FollowingActivitiesBatchDTO{
					P1: models.FollowingActivitiesPageDTO{
						PageInfo:   models.PageInfo{CurrentPage: 1, HasNextPage: true},
						Activities: []models.UserActivityDTO{makeTestActivity(10, 6, 1400)},
					},
					P3: models.FollowingActivitiesPageDTO{
						PageInfo:   models.PageInfo{CurrentPage: 3, HasNextPage: true},
						Activities: nil,
					},
				}, nil
			}
			t.Fatal("fetcher should not be called after HasMorePages() is false")
			return nil, nil
		},
	)
	if waves != 1 || len(extra) != 1 {
		t.Fatalf("expected 1 wave and 1 extra activity, got waves=%d len=%d", waves, len(extra))
	}

	wavesEmpty := 0
	extraEmpty := fetchAdditionalWeekStoriesWithFetcher(
		firstPage,
		true,
		1000,
		func() bool { return true },
		func(createdAtGreater int32, excludeUserIds []int32) (*models.FollowingActivitiesBatchDTO, error) {
			wavesEmpty++
			return &models.FollowingActivitiesBatchDTO{}, nil
		},
	)
	if wavesEmpty != 1 || len(extraEmpty) != 0 {
		t.Fatalf("expected 1 wave and 0 extra activities for empty batch, got waves=%d len=%d", wavesEmpty, len(extraEmpty))
	}
}

func TestFetchAdditionalWeekStoriesStopsWhenBudgetExhausted(t *testing.T) {
	firstPage := []models.UserActivityDTO{
		makeTestActivity(1, 5, 1500),
	}

	budgetChecks := 0
	waves := 0
	extra := fetchAdditionalWeekStoriesWithFetcher(
		firstPage,
		true,
		1000,
		func() bool {
			budgetChecks++
			return budgetChecks <= 1
		},
		func(createdAtGreater int32, excludeUserIds []int32) (*models.FollowingActivitiesBatchDTO, error) {
			waves++
			return &models.FollowingActivitiesBatchDTO{
				P1: models.FollowingActivitiesPageDTO{
					PageInfo:   models.PageInfo{CurrentPage: 1, HasNextPage: true},
					Activities: []models.UserActivityDTO{makeTestActivity(10, 6, 1400)},
				},
				P3: models.FollowingActivitiesPageDTO{
					PageInfo:   models.PageInfo{CurrentPage: 3, HasNextPage: true},
					Activities: []models.UserActivityDTO{makeTestActivity(11, 7, 1300)},
				},
			}, nil
		},
	)

	if waves != 1 || len(extra) != 2 {
		t.Fatalf("expected 1 wave before budget exhaustion and 2 extra activities, got waves=%d len=%d", waves, len(extra))
	}
	if budgetChecks != 2 {
		t.Fatalf("expected 2 budget checks, got %d", budgetChecks)
	}
}

func TestBuildHomeDiscoveryVariablesIncludesCurrentSeason(t *testing.T) {
	vars := buildHomeDiscoveryVariables(&pb.GetHomeDiscoveryRequest{
		CurrentSeason:     "WINTER",
		CurrentSeasonYear: 2026,
		NextSeason:        "SPRING",
		NextSeasonYear:    2026,
		IsAdult:           true,
	})

	if vars["currentSeason"] != "WINTER" {
		t.Fatalf("expected currentSeason WINTER, got %v", vars["currentSeason"])
	}
	if vars["currentSeasonYear"] != int32(2026) {
		t.Fatalf("expected currentSeasonYear 2026, got %v", vars["currentSeasonYear"])
	}
	if vars["nextSeason"] != "SPRING" {
		t.Fatalf("expected nextSeason SPRING, got %v", vars["nextSeason"])
	}
}

func TestBuildDiscoverySectionPageVariablesCurrentSeasonAnime(t *testing.T) {
	_, err := buildDiscoverySectionPageVariables(&pb.GetDiscoverySectionPageRequest{
		Section: "current_season_anime",
	})
	if err == nil || err.Error() != "Must provide currentSeason and currentSeasonYear for current_season_anime" {
		t.Fatalf("expected missing currentSeason error, got %v", err)
	}

	vars, err := buildDiscoverySectionPageVariables(&pb.GetDiscoverySectionPageRequest{
		Section:           "current_season_anime",
		Page:              2,
		PerPage:           20,
		CurrentSeason:     "FALL",
		CurrentSeasonYear: 2026,
		IsAdult:           false,
	})
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if vars["type"] != "ANIME" {
		t.Fatalf("expected type ANIME, got %v", vars["type"])
	}
	if vars["season"] != "FALL" {
		t.Fatalf("expected season FALL, got %v", vars["season"])
	}
	if vars["seasonYear"] != int32(2026) {
		t.Fatalf("expected seasonYear 2026, got %v", vars["seasonYear"])
	}
	sortSlice, ok := vars["sort"].([]string)
	if !ok || !slices.Equal(sortSlice, []string{"TRENDING_DESC"}) {
		t.Fatalf("expected sort [TRENDING_DESC], got %v", vars["sort"])
	}
}
