package models

import pb "goodanime-backend/proto"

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
		PageInfo   PageInfo          `json:"pageInfo"`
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
}

// ToProto converts HomeDiscoveryDTO and any extra stories to GetHomeDiscoveryResponse.
func (d *HomeDiscoveryDTO) ToProto(extraStories []UserActivityDTO) *pb.GetHomeDiscoveryResponse {
	if d == nil {
		return &pb.GetHomeDiscoveryResponse{}
	}

	allActivities := make([]UserActivityDTO, 0, len(d.Stories.Activities)+len(extraStories))
	allActivities = append(allActivities, d.Stories.Activities...)
	allActivities = append(allActivities, extraStories...)

	stories := make([]*pb.UserActivity, 0, len(allActivities))
	for i := range allActivities {
		if protoAct := allActivities[i].ToProto(); protoAct != nil {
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

// FollowingActivitiesPageDTO represents a single aliased page of following activities.
type FollowingActivitiesPageDTO struct {
	PageInfo   PageInfo          `json:"pageInfo"`
	Activities []UserActivityDTO `json:"activities"`
}

// FollowingActivitiesBatchDTO represents a 3-page batched response for following activities.
type FollowingActivitiesBatchDTO struct {
	P1 FollowingActivitiesPageDTO `json:"p1"`
	P2 FollowingActivitiesPageDTO `json:"p2"`
	P3 FollowingActivitiesPageDTO `json:"p3"`
}

// Activities returns all activities across the batched pages in order.
func (b *FollowingActivitiesBatchDTO) Activities() []UserActivityDTO {
	if b == nil {
		return nil
	}
	total := len(b.P1.Activities) + len(b.P2.Activities) + len(b.P3.Activities)
	if total == 0 {
		return nil
	}
	all := make([]UserActivityDTO, 0, total)
	all = append(all, b.P1.Activities...)
	all = append(all, b.P2.Activities...)
	all = append(all, b.P3.Activities...)
	return all
}

// HasMorePages reports whether additional pages exist beyond the batched third page.
func (b *FollowingActivitiesBatchDTO) HasMorePages() bool {
	if b == nil {
		return false
	}
	return len(b.P3.Activities) > 0 && b.P3.PageInfo.HasNextPage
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
