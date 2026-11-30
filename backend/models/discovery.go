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
		Stories:                    stories,
		AiringSoon:                 airingSoon,
		TrendingAnime:              mapMediaMinSlice(d.TrendingAnime.Media),
		TrendingManga:              mapMediaMinSlice(d.TrendingManga.Media),
		NextSeasonAnime:            mapMediaMinSlice(d.NextSeasonAnime.Media),
		NewlyAddedAnime:            mapMediaMinSlice(d.NewlyAddedAnime.Media),
		NewlyAddedManga:            mapMediaMinSlice(d.NewlyAddedManga.Media),
		TrendingAnimeHasNextPage:   d.TrendingAnime.PageInfo.HasNextPage,
		TrendingMangaHasNextPage:   d.TrendingManga.PageInfo.HasNextPage,
		NextSeasonAnimeHasNextPage: d.NextSeasonAnime.PageInfo.HasNextPage,
		NewlyAddedAnimeHasNextPage: d.NewlyAddedAnime.PageInfo.HasNextPage,
		NewlyAddedMangaHasNextPage: d.NewlyAddedManga.PageInfo.HasNextPage,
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
