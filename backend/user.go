package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"
	"fmt"
	"strings"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

//go:embed graphql/user_profile_by_id.graphql
var userProfileByIdQuery string

//go:embed graphql/user_profile_by_name.graphql
var userProfileByNameQuery string

//go:embed graphql/user_follow_counts.graphql
var userFollowCountsQuery string

//go:embed graphql/toggle_follow.graphql
var toggleFollowMutation string

//go:embed graphql/user_activities.graphql
var userActivitiesQuery string

//go:embed graphql/user_favourites.graphql
var userFavouritesQuery string

//go:embed graphql/user_following.graphql
var userFollowingQuery string

//go:embed graphql/user_followers.graphql
var userFollowersQuery string

//go:embed graphql/user_statistics.graphql
var userStatisticsQuery string

// GetUserProfile fetches a user profile by ID or username
//
//export GetUserProfile
func GetUserProfile(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetUserProfileRequest, resp *pb.GetUserProfileResponse) error {
		if req.UserId > 0 {
			data, err := executeGraphQL[models.UserProfileDTO](tk, userProfileByIdQuery, map[string]any{"id": req.UserId})
			if err != nil {
				return err
			}
			resp.Profile = data.ToProto()
			return nil
		}

		if req.Username != "" {
			data, err := executeGraphQL[models.UserProfileDTO](tk, userProfileByNameQuery, map[string]any{"name": req.Username})
			if err != nil {
				return err
			}
			profile := data.ToProto()
			if profile != nil && profile.Id > 0 {
				counts, err := executeGraphQL[models.UserFollowCountsDTO](tk, userFollowCountsQuery, map[string]any{"userId": profile.Id})
				if err == nil {
					profile.FollowersCount = counts.Followers.PageInfo.Total
					profile.FollowingCount = counts.Following.PageInfo.Total
				}
			}
			resp.Profile = profile
			return nil
		}

		return fmt.Errorf("Must provide userId or username")
	})
}

// ToggleFollow toggles the follow state of a user
//
//export ToggleFollow
func ToggleFollow(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.ToggleFollowRequest, resp *pb.ToggleFollowResponse) error {
		data, err := executeGraphQL[models.ToggleFollowDTO](tk, toggleFollowMutation, map[string]any{"userId": req.UserId})
		if err != nil {
			return err
		}
		resp.UserId = data.ToggleFollow.ID
		resp.IsFollowing = data.ToggleFollow.IsFollowing
		return nil
	})
}

// GetUserActivities fetches paginated activities for a user
//
//export GetUserActivities
func GetUserActivities(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetUserActivitiesRequest, resp *pb.GetUserActivitiesResponse) error {
		if req.UserId <= 0 {
			return fmt.Errorf("Must provide userId")
		}
		page, perPage := normalizePagination(req.Page, req.PerPage, 25, 0)
		variables := map[string]any{
			"userId":  req.UserId,
			"page":    page,
			"perPage": perPage,
		}
		setSlice(variables, "types", req.TypeIn)

		data, err := executeGraphQL[models.UserActivitiesPageDTO](tk, userActivitiesQuery, variables)
		if err != nil {
			return err
		}
		resp.PageInfo = data.Page.PageInfo.ToProto()
		resp.Activities = models.MapProto(data.Page.Activities, (*models.UserActivityDTO).ToProto)
		return nil
	})
}

// GetUserFavourites fetches all or single-category paginated favourites for a user
//
//export GetUserFavourites
func GetUserFavourites(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetUserFavouritesRequest, resp *pb.GetUserFavouritesResponse) error {
		if req.UserId <= 0 {
			return fmt.Errorf("Must provide userId")
		}
		page, perPage := normalizePagination(req.Page, req.PerPage, 25, 25)

		var includeAnime, includeManga, includeCharacters, includeStaff, includeStudios bool
		switch strings.ToUpper(strings.TrimSpace(req.Category)) {
		case "":
			includeAnime = true
			includeManga = true
			includeCharacters = true
			includeStaff = true
			includeStudios = true
		case "ANIME":
			includeAnime = true
		case "MANGA":
			includeManga = true
		case "CHARACTERS":
			includeCharacters = true
		case "STAFF":
			includeStaff = true
		case "STUDIOS":
			includeStudios = true
		default:
			return fmt.Errorf("Unsupported favourites category: %s", req.Category)
		}

		variables := map[string]any{
			"userId":            req.UserId,
			"page":              page,
			"perPage":           perPage,
			"includeAnime":      includeAnime,
			"includeManga":      includeManga,
			"includeCharacters": includeCharacters,
			"includeStaff":      includeStaff,
			"includeStudios":    includeStudios,
		}

		data, err := executeGraphQL[models.UserFavouritesDTO](tk, userFavouritesQuery, variables)
		if err != nil {
			return err
		}
		resp.Favourites = data.ToProto()
		return nil
	})
}

// GetUserSocial fetches paginated following or followers for a user
//
//export GetUserSocial
func GetUserSocial(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetUserSocialRequest, resp *pb.GetUserSocialResponse) error {
		if req.UserId <= 0 {
			return fmt.Errorf("Must provide userId")
		}
		page, perPage := normalizePagination(req.Page, req.PerPage, 30, 0)
		variables := map[string]any{
			"userId":  req.UserId,
			"page":    page,
			"perPage": perPage,
		}

		query := userFollowingQuery
		if req.IsFollowers {
			query = userFollowersQuery
		}

		data, err := executeGraphQL[models.UserSocialPageDTO](tk, query, variables)
		if err != nil {
			return err
		}

		rawUsers := data.Page.Following
		if req.IsFollowers {
			rawUsers = data.Page.Followers
		}

		resp.PageInfo = data.Page.PageInfo.ToProto()
		resp.Total = data.Page.PageInfo.Total
		resp.Users = models.MapPtrProto(rawUsers, (*models.SocialUserDTO).ToProto)
		return nil
	})
}

// GetUserStatistics fetches the anime and manga statistics breakdown for a user.
//
//export GetUserStatistics
func GetUserStatistics(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetUserStatisticsRequest, resp *pb.GetUserStatisticsResponse) error {
		data, err := executeGraphQL[models.UserStatisticsResponseDTO](tk, userStatisticsQuery, map[string]any{"userId": req.UserId})
		if err != nil {
			return err
		}
		resp.Statistics = data.ToProto()
		return nil
	})
}
