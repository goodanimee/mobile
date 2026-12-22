package models

import pb "goodanime-backend/proto"

// UserProfile represents a user's profile and media counts.
type UserProfile struct {
	ID          int32          `json:"id"`
	Name        string         `json:"name"`
	About       string         `json:"about"`
	Avatar      UserAvatar     `json:"avatar"`
	BannerImage string         `json:"bannerImage"`
	IsFollowing bool           `json:"isFollowing"`
	IsFollower  bool           `json:"isFollower"`
	CreatedAt   int32          `json:"createdAt"`
	Options     *ViewerOptions `json:"options"`
	Statistics  struct {
		Anime struct {
			Count int32 `json:"count"`
		} `json:"anime"`
		Manga struct {
			Count int32 `json:"count"`
		} `json:"manga"`
	} `json:"statistics"`
}

// ToProto converts UserProfile to its protobuf representation.
func (u *UserProfile) ToProto() *pb.UserProfile {
	if u == nil || u.ID <= 0 {
		return nil
	}
	profile := &pb.UserProfile{
		Id:          u.ID,
		Name:        u.Name,
		About:       u.About,
		Avatar:      u.Avatar.ToProto(),
		BannerImage: u.BannerImage,
		IsFollowing: u.IsFollowing,
		IsFollower:  u.IsFollower,
		CreatedAt:   u.CreatedAt,
		AnimeCount:  u.Statistics.Anime.Count,
		MangaCount:  u.Statistics.Manga.Count,
	}
	if u.Options != nil {
		profile.RestrictMessagesToFollowing = u.Options.RestrictMessagesToFollowing
	}
	return profile
}

// UserProfileDTO represents the DTO for user profile queries.
type UserProfileDTO struct {
	User      UserProfile `json:"User"`
	Followers *struct {
		PageInfo PageInfo `json:"pageInfo"`
	} `json:"followers"`
	Following *struct {
		PageInfo PageInfo `json:"pageInfo"`
	} `json:"following"`
}

// UserFollowCountsDTO represents the DTO for follower and following tallies.
type UserFollowCountsDTO struct {
	Followers struct {
		PageInfo PageInfo `json:"pageInfo"`
	} `json:"followers"`
	Following struct {
		PageInfo PageInfo `json:"pageInfo"`
	} `json:"following"`
}

// ToggleFollowDTO represents the DTO for the ToggleFollow mutation response.
type ToggleFollowDTO struct {
	ToggleFollow struct {
		ID          int32  `json:"id"`
		Name        string `json:"name"`
		IsFollowing bool   `json:"isFollowing"`
	} `json:"ToggleFollow"`
}

// ToProto converts UserProfileDTO to its protobuf representation.
func (u *UserProfileDTO) ToProto() *pb.UserProfile {
	if u == nil {
		return nil
	}
	profile := u.User.ToProto()
	if profile == nil {
		return nil
	}
	if u.Followers != nil {
		profile.FollowersCount = u.Followers.PageInfo.Total
	}
	if u.Following != nil {
		profile.FollowingCount = u.Following.PageInfo.Total
	}
	return profile
}

// SocialUserDTO represents a user item in following/followers queries.
type SocialUserDTO struct {
	ID          int32      `json:"id"`
	Name        string     `json:"name"`
	Avatar      UserAvatar `json:"avatar"`
	IsFollowing bool       `json:"isFollowing"`
	IsFollower  bool       `json:"isFollower"`
}

// ToProto converts SocialUserDTO to its protobuf representation.
func (s *SocialUserDTO) ToProto() *pb.SocialUser {
	if s == nil {
		return nil
	}
	return &pb.SocialUser{
		Id:          s.ID,
		Name:        s.Name,
		Avatar:      s.Avatar.ToProto(),
		IsFollowing: s.IsFollowing,
		IsFollower:  s.IsFollower,
	}
}

// UserSocialPageDTO represents the Page payload for user following and followers queries.
type UserSocialPageDTO struct {
	Page struct {
		PageInfo  PageInfo         `json:"pageInfo"`
		Following []*SocialUserDTO `json:"following"`
		Followers []*SocialUserDTO `json:"followers"`
	} `json:"Page"`
}
