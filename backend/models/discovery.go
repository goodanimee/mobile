package models

import (
	"math"
	"sort"

	pb "goodanime-backend/proto"
)

const maxRecommendedMediaItems = 20

// RecommendedMediaDTO represents a recommended media entry with optional list status.
type RecommendedMediaDTO struct {
	MediaMin
	MediaListEntry *struct {
		ID int32 `json:"id"`
	} `json:"mediaListEntry"`
}

// RecommendationSeedNodeDTO represents a single recommendation edge node on a seed media.
type RecommendationSeedNodeDTO struct {
	Rating              int32                `json:"rating"`
	MediaRecommendation *RecommendedMediaDTO `json:"mediaRecommendation"`
}

// RecommendationSeedMediaDTO represents a seed media item and its top recommendations.
type RecommendationSeedMediaDTO struct {
	ID              int32 `json:"id"`
	Recommendations struct {
		Nodes []RecommendationSeedNodeDTO `json:"nodes"`
	} `json:"recommendations"`
}

// TopRatedMediaListEntryDTO represents a user media list entry used as a recommendation seed.
type TopRatedMediaListEntryDTO struct {
	Score float64                     `json:"score"`
	Media *RecommendationSeedMediaDTO `json:"media"`
}

// AiringScheduleMediaDTO represents media in an airing schedule item.
type AiringScheduleMediaDTO struct {
	MediaMin
	MediaListEntry *struct {
		ID     int32  `json:"id"`
		Status string `json:"status"`
	} `json:"mediaListEntry"`
}

// AiringScheduleItemDTO represents a single airing schedule entry.
type AiringScheduleItemDTO struct {
	ID              int32                   `json:"id"`
	AiringAt        int32                   `json:"airingAt"`
	TimeUntilAiring int32                   `json:"timeUntilAiring"`
	Episode         int32                   `json:"episode"`
	Media           *AiringScheduleMediaDTO `json:"media"`
}

// ToProto converts AiringScheduleItemDTO to its protobuf representation.
func (a *AiringScheduleItemDTO) ToProto() *pb.AiringScheduleItem {
	if a == nil || a.Media == nil || a.Media.ID <= 0 {
		return nil
	}

	onUserList := a.Media.MediaListEntry != nil
	var userListStatus string
	if onUserList {
		userListStatus = a.Media.MediaListEntry.Status
	}

	return &pb.AiringScheduleItem{
		Id:              a.ID,
		AiringAt:        a.AiringAt,
		TimeUntilAiring: a.TimeUntilAiring,
		Episode:         a.Episode,
		Media:           a.Media.MediaMin.ToProto(),
		OnUserList:      onUserList,
		UserListStatus:  userListStatus,
	}
}

// HomeDiscoveryDTO represents the combined GraphQL response for home discovery.
type HomeDiscoveryDTO struct {
	Stories struct {
		Activities []UserActivityDTO `json:"activities"`
	} `json:"stories"`
	AiringSoon struct {
		AiringSchedules []AiringScheduleItemDTO `json:"airingSchedules"`
	} `json:"airingSoon"`
	CurrentSeasonAnime struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"currentSeasonAnime"`
	TrendingAnime struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"trendingAnime"`
	TrendingManga struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"trendingManga"`
	NextSeasonAnime struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"nextSeasonAnime"`
	NewThisYearManga struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"newThisYearManga"`
	RecentlyFinishedManga struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"recentlyFinishedManga"`
	NewlyAddedAnime struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"newlyAddedAnime"`
	NewlyAddedManga struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"newlyAddedManga"`
	ViewerFavourites struct {
		Favourites struct {
			Anime struct {
				Nodes []RecommendationSeedMediaDTO `json:"nodes"`
			} `json:"anime"`
			Manga struct {
				Nodes []RecommendationSeedMediaDTO `json:"nodes"`
			} `json:"manga"`
		} `json:"favourites"`
	} `json:"viewerFavourites"`
	TopRatedAnime struct {
		MediaList []TopRatedMediaListEntryDTO `json:"mediaList"`
	} `json:"topRatedAnime"`
	TopRatedManga struct {
		MediaList []TopRatedMediaListEntryDTO `json:"mediaList"`
	} `json:"topRatedManga"`
}

// ToProto converts HomeDiscoveryDTO to GetHomeDiscoveryResponse.
func (d *HomeDiscoveryDTO) ToProto(allowAdult bool) *pb.GetHomeDiscoveryResponse {
	if d == nil {
		return &pb.GetHomeDiscoveryResponse{}
	}

	stories := make([]*pb.UserActivity, 0, len(d.Stories.Activities))
	for i := range d.Stories.Activities {
		if protoAct := d.Stories.Activities[i].ToProto(); protoAct != nil {
			stories = append(stories, protoAct)
		}
	}

	airingSoon := make([]*pb.AiringScheduleItem, 0, len(d.AiringSoon.AiringSchedules))
	for i := range d.AiringSoon.AiringSchedules {
		if protoItem := d.AiringSoon.AiringSchedules[i].ToProto(); protoItem != nil {
			airingSoon = append(airingSoon, protoItem)
		}
	}

	return &pb.GetHomeDiscoveryResponse{
		Stories:                          stories,
		AiringSoon:                       airingSoon,
		CurrentSeasonAnime:               mapMediaMinSlice(d.CurrentSeasonAnime.Media),
		TrendingAnime:                    mapMediaMinSlice(d.TrendingAnime.Media),
		TrendingManga:                    mapMediaMinSlice(d.TrendingManga.Media),
		NextSeasonAnime:                  mapMediaMinSlice(d.NextSeasonAnime.Media),
		NewThisYearManga:                 mapMediaMinSlice(d.NewThisYearManga.Media),
		RecentlyFinishedManga:            mapMediaMinSlice(d.RecentlyFinishedManga.Media),
		NewlyAddedAnime:                  mapMediaMinSlice(d.NewlyAddedAnime.Media),
		NewlyAddedManga:                  mapMediaMinSlice(d.NewlyAddedManga.Media),
		RecommendedAnime:                 buildRecommendedMedia(d.ViewerFavourites.Favourites.Anime.Nodes, d.TopRatedAnime.MediaList, "ANIME", allowAdult, maxRecommendedMediaItems),
		RecommendedManga:                 buildRecommendedMedia(d.ViewerFavourites.Favourites.Manga.Nodes, d.TopRatedManga.MediaList, "MANGA", allowAdult, maxRecommendedMediaItems),
		CurrentSeasonAnimeHasNextPage:    d.CurrentSeasonAnime.PageInfo.HasNextPage,
		TrendingAnimeHasNextPage:         d.TrendingAnime.PageInfo.HasNextPage,
		TrendingMangaHasNextPage:         d.TrendingManga.PageInfo.HasNextPage,
		NextSeasonAnimeHasNextPage:       d.NextSeasonAnime.PageInfo.HasNextPage,
		NewThisYearMangaHasNextPage:      d.NewThisYearManga.PageInfo.HasNextPage,
		RecentlyFinishedMangaHasNextPage: d.RecentlyFinishedManga.PageInfo.HasNextPage,
		NewlyAddedAnimeHasNextPage:       d.NewlyAddedAnime.PageInfo.HasNextPage,
		NewlyAddedMangaHasNextPage:       d.NewlyAddedManga.PageInfo.HasNextPage,
	}
}

// DiscoverySectionPageDTO represents a paginated page for a single discovery carousel.
type DiscoverySectionPageDTO struct {
	Page struct {
		PageInfo PageInfo   `json:"pageInfo"`
		Media    []MediaMin `json:"media"`
	} `json:"Page"`
}

// ToProto converts DiscoverySectionPageDTO to GetDiscoverySectionPageResponse.
func (d *DiscoverySectionPageDTO) ToProto() *pb.GetDiscoverySectionPageResponse {
	if d == nil {
		return &pb.GetDiscoverySectionPageResponse{}
	}
	return &pb.GetDiscoverySectionPageResponse{
		Media:    mapMediaMinSlice(d.Page.Media),
		PageInfo: d.Page.PageInfo.ToProto(),
	}
}

func mapMediaMinSlice(items []MediaMin) []*pb.MediaMin {
	result := make([]*pb.MediaMin, 0, len(items))
	for i := range items {
		if m := items[i].ToProto(); m != nil {
			result = append(result, m)
		}
	}
	return result
}

type scoredRecommendedMedia struct {
	media     MediaMin
	score     float64
	maxRating int32
}

func buildRecommendedMedia(
	favouriteSeeds []RecommendationSeedMediaDTO,
	topRatedEntries []TopRatedMediaListEntryDTO,
	expectedType string,
	allowAdult bool,
	limit int,
) []*pb.MediaMin {
	seedIDs := make(map[int32]bool)
	for i := range favouriteSeeds {
		if favouriteSeeds[i].ID > 0 {
			seedIDs[favouriteSeeds[i].ID] = true
		}
	}
	for i := range topRatedEntries {
		if topRatedEntries[i].Media != nil && topRatedEntries[i].Media.ID > 0 {
			seedIDs[topRatedEntries[i].Media.ID] = true
		}
	}

	if len(seedIDs) == 0 {
		return nil
	}

	aggregated := make(map[int32]*scoredRecommendedMedia)
	processedSeeds := make(map[int32]bool)

	accumulateSeed := func(seed *RecommendationSeedMediaDTO, weight float64) {
		if seed == nil || seed.ID <= 0 || processedSeeds[seed.ID] {
			return
		}
		processedSeeds[seed.ID] = true
		seenInSeed := make(map[int32]bool)

		for i := range seed.Recommendations.Nodes {
			node := seed.Recommendations.Nodes[i]
			rec := node.MediaRecommendation
			if rec == nil || rec.ID <= 0 || node.Rating <= 0 {
				continue
			}
			if rec.MediaListEntry != nil || rec.Type != expectedType {
				continue
			}
			if !allowAdult && rec.IsAdult {
				continue
			}
			if seedIDs[rec.ID] || seenInSeed[rec.ID] {
				continue
			}
			seenInSeed[rec.ID] = true

			contribution := weight * (1.0 + math.Log2(1.0+float64(node.Rating)))
			entry, exists := aggregated[rec.ID]
			if !exists {
				aggregated[rec.ID] = &scoredRecommendedMedia{
					media:     rec.MediaMin,
					score:     contribution,
					maxRating: node.Rating,
				}
				continue
			}
			entry.score += contribution
			if node.Rating > entry.maxRating {
				entry.maxRating = node.Rating
			}
		}
	}

	for i := range favouriteSeeds {
		accumulateSeed(&favouriteSeeds[i], 1.5)
	}
	for i := range topRatedEntries {
		accumulateSeed(topRatedEntries[i].Media, 1.0)
	}

	if len(aggregated) == 0 {
		return nil
	}

	ranked := make([]*scoredRecommendedMedia, 0, len(aggregated))
	for _, item := range aggregated {
		ranked = append(ranked, item)
	}

	sort.Slice(ranked, func(i, j int) bool {
		if ranked[i].score != ranked[j].score {
			return ranked[i].score > ranked[j].score
		}
		if ranked[i].maxRating != ranked[j].maxRating {
			return ranked[i].maxRating > ranked[j].maxRating
		}
		if ranked[i].media.AverageScore != ranked[j].media.AverageScore {
			return ranked[i].media.AverageScore > ranked[j].media.AverageScore
		}
		return ranked[i].media.ID < ranked[j].media.ID
	})

	if limit > 0 && len(ranked) > limit {
		ranked = ranked[:limit]
	}

	result := make([]*pb.MediaMin, 0, len(ranked))
	for i := range ranked {
		if m := ranked[i].media.ToProto(); m != nil {
			result = append(result, m)
		}
	}
	return result
}
