package models

import pb "goodanime-backend/proto"

// ToProto converts ViewerAvatar to its protobuf representation.
func (a *ViewerAvatar) ToProto() *pb.ViewerAvatar {
	if a == nil {
		return nil
	}
	return &pb.ViewerAvatar{
		Medium: a.Medium,
	}
}

// ToProto converts Viewer to its protobuf representation.
func (v *Viewer) ToProto() *pb.Viewer {
	if v == nil {
		return nil
	}
	res := &pb.Viewer{
		Id:                      v.ID,
		Name:                    v.Name,
		CreatedAt:               v.CreatedAt,
		Privacy:                 v.Privacy,
		Avatar:                  v.Avatar.ToProto(),
		UnreadNotificationCount: v.UnreadNotificationCount,
	}
	if v.MediaListOptions != nil {
		if v.MediaListOptions.AnimeList != nil {
			res.AnimeCustomLists = v.MediaListOptions.AnimeList.CustomLists
		}
		if v.MediaListOptions.MangaList != nil {
			res.MangaCustomLists = v.MediaListOptions.MangaList.CustomLists
		}
	}
	if v.Options != nil {
		res.TitleLanguage = v.Options.TitleLanguage
		res.StaffNameLanguage = v.Options.StaffNameLanguage
		res.DisplayAdultContent = v.Options.DisplayAdultContent
		res.IncludeAdultContentInSearch = v.Options.IncludeAdultContentInSearch
		res.DisplayAdultActivities = v.Options.DisplayAdultActivities
		res.RestrictMessagesToFollowing = v.Options.RestrictMessagesToFollowing
		if v.Options.Timezone != nil {
			res.Timezone = *v.Options.Timezone
		}
		if v.Options.ActivityMergeTime != nil {
			mergeTime := *v.Options.ActivityMergeTime
			res.ActivityMergeTime = &mergeTime
		}
		if v.Options.AiringNotifications != nil {
			airing := *v.Options.AiringNotifications
			res.AiringNotifications = &airing
		}
		res.NotificationOptions = NotificationOptionsToProto(v.Options.NotificationOptions)
	}
	return res
}

// NotificationOption represents a notification preference entry on AniList.
type NotificationOption struct {
	Type    string `json:"type"`
	Enabled bool   `json:"enabled"`
}

// NotificationOptionsToProto converts notification options to protobuf messages, skipping empty types.
func NotificationOptionsToProto(opts []NotificationOption) []*pb.NotificationOption {
	if len(opts) == 0 {
		return nil
	}
	res := make([]*pb.NotificationOption, 0, len(opts))
	for _, opt := range opts {
		if opt.Type == "" {
			continue
		}
		res = append(res, &pb.NotificationOption{
			Type:    opt.Type,
			Enabled: opt.Enabled,
		})
	}
	return res
}

// ViewerOptions represents general user options on AniList.
type ViewerOptions struct {
	TitleLanguage               string               `json:"titleLanguage"`
	StaffNameLanguage           string               `json:"staffNameLanguage"`
	DisplayAdultContent         bool                 `json:"displayAdultContent"`
	IncludeAdultContentInSearch bool                 `json:"includeAdultContentInSearch"`
	DisplayAdultActivities      bool                 `json:"displayAdultActivities"`
	RestrictMessagesToFollowing bool                 `json:"restrictMessagesToFollowing"`
	AiringNotifications         *bool                `json:"airingNotifications"`
	NotificationOptions         []NotificationOption `json:"notificationOptions"`
	Timezone                    *string              `json:"timezone"`
	ActivityMergeTime           *int32               `json:"activityMergeTime"`
}

// MediaListTypeOptions represents custom lists and settings for anime or manga
type MediaListTypeOptions struct {
	CustomLists  []string `json:"customLists"`
	SectionOrder []string `json:"sectionOrder"`
}

// MediaListOptions represents list options for a user
type MediaListOptions struct {
	AnimeList *MediaListTypeOptions `json:"animeList"`
	MangaList *MediaListTypeOptions `json:"mangaList"`
}

// ViewerAvatar represents the avatar for a viewer
type ViewerAvatar struct {
	Medium string `json:"medium"`
}

// Viewer represents a user on the platform
type Viewer struct {
	ID                      int32             `json:"id"`
	Name                    string            `json:"name"`
	CreatedAt               int32             `json:"createdAt"`
	Privacy                 string            `json:"privacy"`
	UnreadNotificationCount int32             `json:"unreadNotificationCount"`
	Avatar                  ViewerAvatar      `json:"avatar"`
	Options                 *ViewerOptions    `json:"options"`
	MediaListOptions        *MediaListOptions `json:"mediaListOptions"`
}

// ViewerDTO represents the DTO for a viewer query
type ViewerDTO struct {
	Viewer Viewer `json:"Viewer"`
}

// UpdateUserDTO represents the DTO for the UpdateUser mutation response
type UpdateUserDTO struct {
	UpdateUser struct {
		About            *string           `json:"about"`
		Options          *ViewerOptions    `json:"options"`
		MediaListOptions *MediaListOptions `json:"mediaListOptions"`
	} `json:"UpdateUser"`
}
