package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"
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
	tk := C.GoString(token)
	pbResponse := &pb.GetUserProfileResponse{}

	var req pb.GetUserProfileRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.UserId > 0 {
		variables := map[string]any{
			"id": req.UserId,
		}
		data, err := executeGraphQL[models.UserProfileDTO](tk, userProfileByIdQuery, variables)
		if err != nil {
			pbResponse.Error = err.Error()
			return marshalAndReturn(pbResponse, outLen)
		}
		pbResponse.Profile = data.ToProto()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.Username != "" {
		variables := map[string]any{
			"name": req.Username,
		}
		data, err := executeGraphQL[models.UserProfileDTO](tk, userProfileByNameQuery, variables)
		if err != nil {
			pbResponse.Error = err.Error()
			return marshalAndReturn(pbResponse, outLen)
		}
		profile := data.ToProto()
		if profile != nil && profile.Id > 0 {
			countVars := map[string]any{
				"userId": profile.Id,
			}
			counts, err := executeGraphQL[models.UserFollowCountsDTO](tk, userFollowCountsQuery, countVars)
			if err == nil {
				profile.FollowersCount = counts.Followers.PageInfo.Total
				profile.FollowingCount = counts.Following.PageInfo.Total
			}
		}
		pbResponse.Profile = profile
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.Error = "Must provide userId or username"
	return marshalAndReturn(pbResponse, outLen)
}

// ToggleFollow toggles the follow state of a user
//
//export ToggleFollow
func ToggleFollow(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.ToggleFollowResponse{}

	var req pb.ToggleFollowRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"userId": req.UserId,
	}

	data, err := executeGraphQL[models.ToggleFollowDTO](tk, toggleFollowMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.UserId = data.ToggleFollow.ID
	pbResponse.IsFollowing = data.ToggleFollow.IsFollowing
	return marshalAndReturn(pbResponse, outLen)
}

// GetUserActivities fetches paginated activities for a user
//
//export GetUserActivities
func GetUserActivities(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetUserActivitiesResponse{}

	var req pb.GetUserActivitiesRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.UserId <= 0 {
		pbResponse.Error = "Must provide userId"
		return marshalAndReturn(pbResponse, outLen)
	}

	page := req.Page
	if page <= 0 {
		page = 1
	}
	perPage := req.PerPage
	if perPage <= 0 {
		perPage = 25
	}

	variables := map[string]any{
		"userId":  req.UserId,
		"page":    page,
		"perPage": perPage,
	}
	if len(req.TypeIn) > 0 {
		variables["types"] = req.TypeIn
	}

	data, err := executeGraphQL[models.UserActivitiesPageDTO](tk, userActivitiesQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.PageInfo = data.Page.PageInfo.ToProto()
	pbResponse.Activities = models.MapProto(data.Page.Activities, (*models.UserActivityDTO).ToProto)
	return marshalAndReturn(pbResponse, outLen)
}

// GetUserFavourites fetches all or single-category paginated favourites for a user
//
//export GetUserFavourites
func GetUserFavourites(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetUserFavouritesResponse{}

	var req pb.GetUserFavouritesRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.UserId <= 0 {
		pbResponse.Error = "Must provide userId"
		return marshalAndReturn(pbResponse, outLen)
	}

	page := req.Page
	if page <= 0 {
		page = 1
	}
	perPage := req.PerPage
	if perPage <= 0 || perPage > 25 {
		perPage = 25
	}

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
		pbResponse.Error = "Unsupported favourites category: " + req.Category
		return marshalAndReturn(pbResponse, outLen)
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
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.Favourites = data.ToProto()
	return marshalAndReturn(pbResponse, outLen)
}

// GetUserSocial fetches paginated following or followers for a user
//
//export GetUserSocial
func GetUserSocial(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetUserSocialResponse{}

	var req pb.GetUserSocialRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.UserId <= 0 {
		pbResponse.Error = "Must provide userId"
		return marshalAndReturn(pbResponse, outLen)
	}

	page := req.Page
	if page <= 0 {
		page = 1
	}
	perPage := req.PerPage
	if perPage <= 0 {
		perPage = 30
	}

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
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	rawUsers := data.Page.Following
	if req.IsFollowers {
		rawUsers = data.Page.Followers
	}

	pbResponse.PageInfo = data.Page.PageInfo.ToProto()
	pbResponse.Total = data.Page.PageInfo.Total
	pbResponse.Users = models.MapPtrProto(rawUsers, (*models.SocialUserDTO).ToProto)
	return marshalAndReturn(pbResponse, outLen)
}

// GetUserStatistics fetches the anime and manga statistics breakdown for a user.
//
//export GetUserStatistics
func GetUserStatistics(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetUserStatisticsResponse{}

	var req pb.GetUserStatisticsRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"userId": req.UserId,
	}

	data, err := executeGraphQL[models.UserStatisticsResponseDTO](tk, userStatisticsQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.Statistics = data.ToProto()
	return marshalAndReturn(pbResponse, outLen)
}
