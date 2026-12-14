package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	_ "embed"
	"fmt"

	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

//go:embed graphql/notifications.graphql
var notificationsQuery string

//go:embed graphql/unread_notification_count.graphql
var unreadNotificationCountQuery string

//go:embed graphql/approve_follow_request.graphql
var approveFollowRequestMutation string

//go:embed graphql/decline_follow_request.graphql
var declineFollowRequestMutation string

// GetNotifications fetches paginated notifications for the authenticated user.
//
//export GetNotifications
func GetNotifications(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.GetNotificationsRequest, resp *pb.GetNotificationsResponse) error {
		if tk == "" {
			return fmt.Errorf("Not authenticated")
		}
		page, perPage := normalizePagination(req.Page, req.PerPage, 25, 50)
		variables := map[string]any{
			"page":                   page,
			"perPage":                perPage,
			"resetNotificationCount": req.ResetNotificationCount,
		}
		setSlice(variables, "typeIn", req.TypeIn)
		data, err := executeGraphQL[models.NotificationsPageDTO](tk, notificationsQuery, variables)
		if err != nil {
			return err
		}
		resp.PageInfo, resp.Notifications = data.ToProto()
		return nil
	})
}

// GetUnreadNotificationCount fetches the unread notification count for the authenticated user.
//
//export GetUnreadNotificationCount
func GetUnreadNotificationCount(token *C.char, outLen *C.int) *C.uint8_t {
	return handleTokenFFI(token, outLen, func(tk string, resp *pb.GetUnreadNotificationCountResponse) error {
		if tk == "" {
			return fmt.Errorf("Not authenticated")
		}
		data, err := executeGraphQL[models.UnreadNotificationCountDTO](tk, unreadNotificationCountQuery, nil)
		if err != nil {
			return err
		}
		resp.UnreadCount = data.Viewer.UnreadNotificationCount
		return nil
	})
}

// RespondFollowRequest approves or declines a pending follow request.
//
//export RespondFollowRequest
func RespondFollowRequest(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.RespondFollowRequestRequest, resp *pb.RespondFollowRequestResponse) error {
		if tk == "" {
			return fmt.Errorf("Not authenticated")
		}
		if req.UserId <= 0 {
			return fmt.Errorf("Must provide userId")
		}
		mutation := declineFollowRequestMutation
		if req.Approve {
			mutation = approveFollowRequestMutation
		}
		data, err := executeGraphQL[models.FollowRequestActionDTO](tk, mutation, map[string]any{"userId": req.UserId})
		if err != nil {
			return err
		}
		result := data.DeclineFollowRequest
		if req.Approve {
			result = data.ApproveFollowRequest
		}
		if result == nil {
			return fmt.Errorf("Failed to respond to follow request")
		}
		resp.UserId = result.ID
		resp.IsFollower = result.IsFollower
		return nil
	})
}
