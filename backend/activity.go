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
	"unicode/utf8"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

//go:embed graphql/activity_by_id.graphql
var activityByIdQuery string

//go:embed graphql/activity_replies.graphql
var activityRepliesQuery string

//go:embed graphql/save_activity_reply.graphql
var saveActivityReplyMutation string

//go:embed graphql/toggle_activity_reply_like.graphql
var toggleActivityReplyLikeMutation string

//go:embed graphql/activity_feed.graphql
var activityFeedQuery string

//go:embed graphql/save_text_activity.graphql
var saveTextActivityMutation string

//go:embed graphql/save_message_activity.graphql
var saveMessageActivityMutation string

//go:embed graphql/delete_activity.graphql
var deleteActivityMutation string

//go:embed graphql/delete_activity_reply.graphql
var deleteActivityReplyMutation string

// GetActivityById fetches a single activity by ID.
//
//export GetActivityById
func GetActivityById(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetActivityByIdResponse{}

	var req pb.GetActivityByIdRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.ActivityId <= 0 {
		pbResponse.Error = "Must provide activityId"
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"activityId": req.ActivityId,
	}

	data, err := executeGraphQL[models.ActivityDTO](tk, activityByIdQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if data.Activity != nil {
		pbResponse.Activity = data.Activity.ToProto()
	} else {
		pbResponse.Error = "Activity not found"
	}
	return marshalAndReturn(pbResponse, outLen)
}

// GetActivityReplies fetches paginated replies for an activity.
//
//export GetActivityReplies
func GetActivityReplies(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetActivityRepliesResponse{}

	var req pb.GetActivityRepliesRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.ActivityId <= 0 {
		pbResponse.Error = "Must provide activityId"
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
		"activityId": req.ActivityId,
		"page":       page,
		"perPage":    perPage,
	}

	data, err := executeGraphQL[models.ActivityRepliesPageDTO](tk, activityRepliesQuery, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.PageInfo = data.Page.PageInfo.ToProto()
	pbResponse.Total = data.Page.PageInfo.Total
	replies := make([]*pb.ActivityReply, 0, len(data.Page.ActivityReplies))
	for i := range data.Page.ActivityReplies {
		if protoItem := data.Page.ActivityReplies[i].ToProto(); protoItem != nil {
			replies = append(replies, protoItem)
		}
	}
	pbResponse.Replies = replies
	return marshalAndReturn(pbResponse, outLen)
}

// SaveActivityReply creates or updates an activity reply.
//
//export SaveActivityReply
func SaveActivityReply(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.SaveActivityReplyResponse{}

	var req pb.SaveActivityReplyRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.ActivityId <= 0 {
		pbResponse.Error = "Must provide activityId"
		return marshalAndReturn(pbResponse, outLen)
	}
	if req.Text == "" {
		pbResponse.Error = "Must provide text"
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"activityId": req.ActivityId,
		"text":       req.Text,
	}
	if req.GetReplyId() > 0 {
		variables["replyId"] = req.GetReplyId()
	}

	data, err := executeGraphQL[models.SaveActivityReplyDTO](tk, saveActivityReplyMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if data.SaveActivityReply != nil {
		pbResponse.Reply = data.SaveActivityReply.ToProto()
	} else {
		pbResponse.Error = "Failed to save reply"
	}
	return marshalAndReturn(pbResponse, outLen)
}

// ToggleActivityReplyLike toggles the like status of an activity reply.
//
//export ToggleActivityReplyLike
func ToggleActivityReplyLike(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.ToggleActivityReplyLikeResponse{}

	var req pb.ToggleActivityReplyLikeRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.ReplyId <= 0 {
		pbResponse.Error = "Must provide replyId"
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"replyId": req.ReplyId,
	}

	data, err := executeGraphQL[models.ToggleActivityReplyLikeDTO](tk, toggleActivityReplyLikeMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.ReplyId = req.ReplyId
	likedUserIds := make([]int32, 0, len(data.ToggleLike))
	for _, user := range data.ToggleLike {
		likedUserIds = append(likedUserIds, user.ID)
	}
	pbResponse.LikedUserIds = likedUserIds
	return marshalAndReturn(pbResponse, outLen)
}

func buildActivityFeedVariables(req *pb.GetActivityFeedRequest) map[string]any {
	if req == nil {
		req = &pb.GetActivityFeedRequest{}
	}

	page := req.Page
	if page <= 0 {
		page = 1
	}
	perPage := req.PerPage
	if perPage <= 0 {
		perPage = 25
	} else if perPage > 50 {
		perPage = 50
	}

	variables := map[string]any{
		"page":    page,
		"perPage": perPage,
	}
	if req.IsFollowing {
		variables["isFollowing"] = true
	}
	if req.HasReplies {
		variables["hasReplies"] = true
	}
	if len(req.TypeIn) > 0 {
		variables["types"] = req.TypeIn
	} else {
		variables["types"] = []string{"TEXT", "ANIME_LIST", "MANGA_LIST"}
	}
	return variables
}

// GetActivityFeed fetches the global or following activity feed.
//
//export GetActivityFeed
func GetActivityFeed(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.GetActivityFeedResponse{}

	var req pb.GetActivityFeedRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	data, err := executeGraphQL[models.UserActivitiesPageDTO](tk, activityFeedQuery, buildActivityFeedVariables(&req))
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.PageInfo = data.Page.PageInfo.ToProto()
	activities := make([]*pb.UserActivity, 0, len(data.Page.Activities))
	for i := range data.Page.Activities {
		if protoItem := data.Page.Activities[i].ToProto(); protoItem != nil {
			activities = append(activities, protoItem)
		}
	}
	pbResponse.Activities = activities
	return marshalAndReturn(pbResponse, outLen)
}

func validateTrimmedLength(raw string, minLen, maxLen int, fieldName string) (string, error) {
	trimmed := strings.TrimSpace(raw)
	length := utf8.RuneCountInString(trimmed)
	if length < minLen || length > maxLen {
		return "", fmt.Errorf("%s must be between %d and %d characters", fieldName, minLen, maxLen)
	}
	return trimmed, nil
}

// SaveTextActivity creates or updates a text activity on AniList.
//
//export SaveTextActivity
func SaveTextActivity(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.SaveTextActivityResponse{}

	var req pb.SaveTextActivityRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	text, err := validateTrimmedLength(req.Text, 5, 10000, "Text")
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"text": text,
	}
	if req.Id > 0 {
		variables["id"] = req.Id
	}

	data, err := executeGraphQL[models.SaveTextActivityDTO](tk, saveTextActivityMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if data.SaveTextActivity != nil {
		pbResponse.Activity = data.SaveTextActivity.ToProto()
	} else {
		pbResponse.Error = "Failed to save text activity"
	}
	return marshalAndReturn(pbResponse, outLen)
}

// SaveMessageActivity creates or updates a message activity on AniList.
//
//export SaveMessageActivity
func SaveMessageActivity(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.SaveMessageActivityResponse{}

	var req pb.SaveMessageActivityRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.Id <= 0 && req.RecipientId <= 0 {
		pbResponse.Error = "Must provide recipientId"
		return marshalAndReturn(pbResponse, outLen)
	}

	message, err := validateTrimmedLength(req.Message, 2, 10000, "Message")
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"message": message,
		"private": req.IsPrivate,
	}
	if req.Id > 0 {
		variables["id"] = req.Id
	}
	if req.RecipientId > 0 {
		variables["recipientId"] = req.RecipientId
	}

	data, err := executeGraphQL[models.SaveMessageActivityDTO](tk, saveMessageActivityMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if data.SaveMessageActivity != nil {
		pbResponse.Activity = data.SaveMessageActivity.ToProto()
	} else {
		pbResponse.Error = "Failed to save message activity"
	}
	return marshalAndReturn(pbResponse, outLen)
}

// DeleteActivity deletes an activity on AniList.
//
//export DeleteActivity
func DeleteActivity(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.DeleteActivityResponse{}

	var req pb.DeleteActivityRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.Id <= 0 {
		pbResponse.Error = "Must provide id"
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"id": req.Id,
	}

	data, err := executeGraphQL[models.DeleteActivityDTO](tk, deleteActivityMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.Deleted = data.DeleteActivity.Deleted
	return marshalAndReturn(pbResponse, outLen)
}

// DeleteActivityReply deletes an activity reply on AniList.
//
//export DeleteActivityReply
func DeleteActivityReply(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	tk := C.GoString(token)
	pbResponse := &pb.DeleteActivityReplyResponse{}

	var req pb.DeleteActivityReplyRequest
	if err := decodeRequest(reqPtr, reqLen, &req); err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	if req.Id <= 0 {
		pbResponse.Error = "Must provide id"
		return marshalAndReturn(pbResponse, outLen)
	}

	variables := map[string]any{
		"id": req.Id,
	}

	data, err := executeGraphQL[models.DeleteActivityReplyDTO](tk, deleteActivityReplyMutation, variables)
	if err != nil {
		pbResponse.Error = err.Error()
		return marshalAndReturn(pbResponse, outLen)
	}

	pbResponse.Deleted = data.DeleteActivityReply.Deleted
	return marshalAndReturn(pbResponse, outLen)
}
