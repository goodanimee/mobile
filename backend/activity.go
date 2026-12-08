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
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetActivityByIdRequest, resp *pb.GetActivityByIdResponse) error {
		if req.ActivityId <= 0 {
			return fmt.Errorf("Must provide activityId")
		}
		data, err := executeGraphQL[models.ActivityDTO](tk, activityByIdQuery, map[string]any{"activityId": req.ActivityId})
		if err != nil {
			return err
		}
		if data.Activity == nil {
			return fmt.Errorf("Activity not found")
		}
		resp.Activity = data.Activity.ToProto()
		return nil
	})
}

// GetActivityReplies fetches paginated replies for an activity.
//
//export GetActivityReplies
func GetActivityReplies(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetActivityRepliesRequest, resp *pb.GetActivityRepliesResponse) error {
		if req.ActivityId <= 0 {
			return fmt.Errorf("Must provide activityId")
		}
		page, perPage := normalizePagination(req.Page, req.PerPage, 25, 0)
		variables := map[string]any{
			"activityId": req.ActivityId,
			"page":       page,
			"perPage":    perPage,
		}
		data, err := executeGraphQL[models.ActivityRepliesPageDTO](tk, activityRepliesQuery, variables)
		if err != nil {
			return err
		}
		resp.PageInfo = data.Page.PageInfo.ToProto()
		resp.Total = data.Page.PageInfo.Total
		resp.Replies = models.MapProto(data.Page.ActivityReplies, (*models.ActivityReplyDTO).ToProto)
		return nil
	})
}

// SaveActivityReply creates or updates an activity reply.
//
//export SaveActivityReply
func SaveActivityReply(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.SaveActivityReplyRequest, resp *pb.SaveActivityReplyResponse) error {
		if req.ActivityId <= 0 {
			return fmt.Errorf("Must provide activityId")
		}
		if req.Text == "" {
			return fmt.Errorf("Must provide text")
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
			return err
		}
		if data.SaveActivityReply == nil {
			return fmt.Errorf("Failed to save reply")
		}
		resp.Reply = data.SaveActivityReply.ToProto()
		return nil
	})
}

// ToggleActivityReplyLike toggles the like status of an activity reply.
//
//export ToggleActivityReplyLike
func ToggleActivityReplyLike(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.ToggleActivityReplyLikeRequest, resp *pb.ToggleActivityReplyLikeResponse) error {
		if req.ReplyId <= 0 {
			return fmt.Errorf("Must provide replyId")
		}
		data, err := executeGraphQL[models.ToggleLikeDTO](tk, toggleActivityReplyLikeMutation, map[string]any{"replyId": req.ReplyId})
		if err != nil {
			return err
		}
		resp.ReplyId = req.ReplyId
		likedUserIds := make([]int32, 0, len(data.ToggleLike))
		for _, user := range data.ToggleLike {
			likedUserIds = append(likedUserIds, user.ID)
		}
		resp.LikedUserIds = likedUserIds
		return nil
	})
}

func buildActivityFeedVariables(req *pb.GetActivityFeedRequest) map[string]any {
	if req == nil {
		req = &pb.GetActivityFeedRequest{}
	}

	page, perPage := normalizePagination(req.Page, req.PerPage, 25, 50)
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
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetActivityFeedRequest, resp *pb.GetActivityFeedResponse) error {
		data, err := executeGraphQL[models.UserActivitiesPageDTO](tk, activityFeedQuery, buildActivityFeedVariables(req))
		if err != nil {
			return err
		}
		resp.PageInfo = data.Page.PageInfo.ToProto()
		resp.Activities = models.MapProto(data.Page.Activities, (*models.UserActivityDTO).ToProto)
		return nil
	})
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
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.SaveTextActivityRequest, resp *pb.SaveTextActivityResponse) error {
		text, err := validateTrimmedLength(req.Text, 5, 10000, "Text")
		if err != nil {
			return err
		}
		variables := map[string]any{"text": text}
		if req.Id > 0 {
			variables["id"] = req.Id
		}
		data, err := executeGraphQL[models.SaveTextActivityDTO](tk, saveTextActivityMutation, variables)
		if err != nil {
			return err
		}
		if data.SaveTextActivity == nil {
			return fmt.Errorf("Failed to save text activity")
		}
		resp.Activity = data.SaveTextActivity.ToProto()
		return nil
	})
}

// SaveMessageActivity creates or updates a message activity on AniList.
//
//export SaveMessageActivity
func SaveMessageActivity(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.SaveMessageActivityRequest, resp *pb.SaveMessageActivityResponse) error {
		if req.Id <= 0 && req.RecipientId <= 0 {
			return fmt.Errorf("Must provide recipientId")
		}
		message, err := validateTrimmedLength(req.Message, 2, 10000, "Message")
		if err != nil {
			return err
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
			return err
		}
		if data.SaveMessageActivity == nil {
			return fmt.Errorf("Failed to save message activity")
		}
		resp.Activity = data.SaveMessageActivity.ToProto()
		return nil
	})
}

func deleteById[Req any, Resp any, DTO any, PReq protoPointer[Req], PResp protoPointer[Resp]](
	reqPtr *C.uint8_t,
	reqLen C.int,
	token *C.char,
	outLen *C.int,
	mutation string,
	getID func(PReq) int32,
	extractDeleted func(*DTO) bool,
	setDeleted func(PResp, bool),
) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req PReq, resp PResp) error {
		id := getID(req)
		if id <= 0 {
			return fmt.Errorf("Must provide id")
		}
		data, err := executeGraphQL[DTO](tk, mutation, map[string]any{"id": id})
		if err != nil {
			return err
		}
		setDeleted(resp, extractDeleted(data))
		return nil
	})
}

// DeleteActivity deletes an activity on AniList.
//
//export DeleteActivity
func DeleteActivity(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return deleteById(
		reqPtr, reqLen, token, outLen, deleteActivityMutation,
		func(req *pb.DeleteActivityRequest) int32 { return req.Id },
		func(data *models.DeleteActivityDTO) bool { return data.DeleteActivity.Deleted },
		func(resp *pb.DeleteActivityResponse, deleted bool) { resp.Deleted = deleted },
	)
}

// DeleteActivityReply deletes an activity reply on AniList.
//
//export DeleteActivityReply
func DeleteActivityReply(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return deleteById(
		reqPtr, reqLen, token, outLen, deleteActivityReplyMutation,
		func(req *pb.DeleteActivityReplyRequest) int32 { return req.Id },
		func(data *models.DeleteActivityReplyDTO) bool { return data.DeleteActivityReply.Deleted },
		func(resp *pb.DeleteActivityReplyResponse, deleted bool) { resp.Deleted = deleted },
	)
}
