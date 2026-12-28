package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

//go:embed graphql/media_details.graphql
var mediaDetailsQuery string

//go:embed graphql/media_staff.graphql
var mediaStaffQuery string

//go:embed graphql/media_characters.graphql
var mediaCharactersQuery string

//go:embed graphql/media_recommendations.graphql
var mediaRecommendationsQuery string

//go:embed graphql/media_reviews.graphql
var mediaReviewsQuery string

//go:embed graphql/media_activities.graphql
var mediaActivitiesQuery string

//go:embed graphql/toggle_favourite_anime.graphql
var toggleFavouriteAnimeMutation string

//go:embed graphql/toggle_favourite_manga.graphql
var toggleFavouriteMangaMutation string

//go:embed graphql/toggle_activity_like.graphql
var toggleActivityLikeMutation string

//go:embed graphql/rate_review.graphql
var rateReviewMutation string

func fetchMediaPage[Req any, Resp any, PReq protoPointer[Req], PResp protoPointer[Resp]](
	reqPtr *C.uint8_t,
	reqLen C.int,
	token *C.char,
	outLen *C.int,
	query string,
	params func(PReq) (int32, int32, int32),
	setMedia func(PResp, *pb.Media),
) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req PReq, resp PResp) error {
		mediaID, page, perPage := params(req)
		variables := map[string]any{
			"mediaId": mediaID,
			"page":    page,
			"perPage": perPage,
		}
		data, err := executeGraphQL[models.MediaDTO](tk, query, variables)
		if err != nil {
			return err
		}
		setMedia(resp, data.Media.ToProto())
		return nil
	})
}

func toggleFavouriteMedia[Req any, Resp any, PReq protoPointer[Req], PResp protoPointer[Resp]](
	reqPtr *C.uint8_t,
	reqLen C.int,
	token *C.char,
	outLen *C.int,
	mutation string,
	varKey string,
	getID func(PReq) int32,
	extractNodes func(*models.ToggleFavouriteDTO) []models.ToggleFavouriteNode,
	setResult func(PResp, int32, bool),
) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req PReq, resp PResp) error {
		id := getID(req)
		data, err := executeGraphQL[models.ToggleFavouriteDTO](tk, mutation, map[string]any{varKey: id})
		if err != nil {
			return err
		}
		nodes := extractNodes(data)
		isFav := false
		for _, node := range nodes {
			if node.ID == id {
				isFav = node.IsFavourite
				break
			}
		}
		setResult(resp, id, isFav)
		return nil
	})
}

// FetchMediaDetails returns full details for a media ID
//
//export FetchMediaDetails
func FetchMediaDetails(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchMediaDetailsRequest, resp *pb.FetchMediaDetailsResponse) error {
		data, err := executeGraphQL[models.MediaDTO](tk, mediaDetailsQuery, map[string]any{"mediaId": req.MediaId})
		if err != nil {
			return err
		}
		resp.Media = data.Media.ToProto()
		return nil
	})
}

// FetchMediaStaff returns paginated staff for a media ID
//
//export FetchMediaStaff
func FetchMediaStaff(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchMediaPage(
		reqPtr, reqLen, token, outLen, mediaStaffQuery,
		func(req *pb.FetchMediaStaffRequest) (int32, int32, int32) {
			return req.MediaId, req.Page, req.PerPage
		},
		func(resp *pb.FetchMediaStaffResponse, m *pb.Media) { resp.Media = m },
	)
}

// FetchMediaCharacters returns paginated characters for a media ID
//
//export FetchMediaCharacters
func FetchMediaCharacters(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchMediaPage(
		reqPtr, reqLen, token, outLen, mediaCharactersQuery,
		func(req *pb.FetchMediaCharactersRequest) (int32, int32, int32) {
			return req.MediaId, req.Page, req.PerPage
		},
		func(resp *pb.FetchMediaCharactersResponse, m *pb.Media) { resp.Media = m },
	)
}

// FetchMediaRecommendations returns paginated recommendations for a media ID
//
//export FetchMediaRecommendations
func FetchMediaRecommendations(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchMediaPage(
		reqPtr, reqLen, token, outLen, mediaRecommendationsQuery,
		func(req *pb.FetchMediaRecommendationsRequest) (int32, int32, int32) {
			return req.MediaId, req.Page, req.PerPage
		},
		func(resp *pb.FetchMediaRecommendationsResponse, m *pb.Media) { resp.Media = m },
	)
}

// ToggleFavouriteAnime toggles favourite status of an anime on AniList
//
//export ToggleFavouriteAnime
func ToggleFavouriteAnime(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return toggleFavouriteMedia(
		reqPtr, reqLen, token, outLen, toggleFavouriteAnimeMutation, "animeId",
		func(req *pb.ToggleFavouriteAnimeRequest) int32 { return req.AnimeId },
		func(data *models.ToggleFavouriteDTO) []models.ToggleFavouriteNode {
			return data.ToggleFavourite.Anime.Nodes
		},
		func(resp *pb.ToggleFavouriteAnimeResponse, id int32, isFav bool) {
			resp.AnimeId = id
			resp.IsFavourite = isFav
		},
	)
}

// ToggleFavouriteManga toggles the favourite status of a manga on AniList.
//
//export ToggleFavouriteManga
func ToggleFavouriteManga(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return toggleFavouriteMedia(
		reqPtr, reqLen, token, outLen, toggleFavouriteMangaMutation, "mangaId",
		func(req *pb.ToggleFavouriteMangaRequest) int32 { return req.MangaId },
		func(data *models.ToggleFavouriteDTO) []models.ToggleFavouriteNode {
			return data.ToggleFavourite.Manga.Nodes
		},
		func(resp *pb.ToggleFavouriteMangaResponse, id int32, isFav bool) {
			resp.MangaId = id
			resp.IsFavourite = isFav
		},
	)
}

// ToggleActivityLike toggles the like status of an activity on AniList
//
//export ToggleActivityLike
func ToggleActivityLike(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.ToggleActivityLikeRequest, resp *pb.ToggleActivityLikeResponse) error {
		data, err := executeGraphQL[models.ToggleLikeDTO](tk, toggleActivityLikeMutation, map[string]any{"activityId": req.ActivityId})
		if err != nil {
			return err
		}
		resp.ActivityId = req.ActivityId
		for _, user := range data.ToggleLike {
			resp.LikedUserIds = append(resp.LikedUserIds, user.ID)
		}
		return nil
	})
}

// FetchMediaReviews returns paginated reviews for a media ID
//
//export FetchMediaReviews
func FetchMediaReviews(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return fetchMediaPage(
		reqPtr, reqLen, token, outLen, mediaReviewsQuery,
		func(req *pb.FetchMediaReviewsRequest) (int32, int32, int32) {
			return req.MediaId, req.Page, req.PerPage
		},
		func(resp *pb.FetchMediaReviewsResponse, m *pb.Media) { resp.Media = m },
	)
}

// RateReview rates a review on AniList.
//
//export RateReview
func RateReview(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.RateReviewRequest, resp *pb.RateReviewResponse) error {
		ratingStr := "NO_VOTE"
		switch req.Rating {
		case pb.ReviewUserRating_REVIEW_USER_RATING_UP_VOTE:
			ratingStr = "UP_VOTE"
		case pb.ReviewUserRating_REVIEW_USER_RATING_DOWN_VOTE:
			ratingStr = "DOWN_VOTE"
		}
		variables := map[string]any{
			"reviewId": req.ReviewId,
			"rating":   ratingStr,
		}
		data, err := executeGraphQL[models.RateReviewDTO](tk, rateReviewMutation, variables)
		if err != nil {
			return err
		}
		resp.Review = data.RateReview.ToProto()
		return nil
	})
}

// FetchMediaActivities returns paginated recent activities for a media ID.
//
//export FetchMediaActivities
func FetchMediaActivities(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchMediaActivitiesRequest, resp *pb.FetchMediaActivitiesResponse) error {
		variables := map[string]any{
			"mediaId": req.MediaId,
			"page":    req.Page,
			"perPage": req.PerPage,
		}
		data, err := executeGraphQL[models.PageDTO](tk, mediaActivitiesQuery, variables)
		if err != nil {
			return err
		}
		resp.PageInfo = data.Page.PageInfo.ToProto()
		resp.Activities = models.MapProto(data.Page.Activities, (*models.ListActivity).ToProto)
		return nil
	})
}
