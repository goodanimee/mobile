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

//go:embed graphql/viewer.graphql
var viewerQuery string

//go:embed graphql/update_user_options.graphql
var updateUserOptionsMutation string

// FetchViewer returns authenticated user profile from AniList
//
//export FetchViewer
func FetchViewer(token *C.char, outLen *C.int) *C.uint8_t {
	return handleTokenFFI(token, outLen, func(tk string, resp *pb.FetchViewerResponse) error {
		data, err := executeGraphQL[models.ViewerDTO](tk, viewerQuery, nil)
		if err != nil {
			return err
		}
		resp.Viewer = data.Viewer.ToProto()
		return nil
	})
}

// UpdateUserOptions updates authenticated user options on AniList
//
//export UpdateUserOptions
func UpdateUserOptions(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.UpdateUserOptionsRequest, resp *pb.UpdateUserOptionsResponse) error {
		variables := map[string]any{}
		setPtr(variables, "titleLanguage", req.TitleLanguage)
		setPtr(variables, "staffNameLanguage", req.StaffNameLanguage)
		setPtr(variables, "displayAdultContent", req.DisplayAdultContent)
		setPtr(variables, "includeAdultContentInSearch", req.IncludeAdultContentInSearch)
		setPtr(variables, "displayAdultActivities", req.DisplayAdultActivities)
		setPtr(variables, "restrictMessagesToFollowing", req.RestrictMessagesToFollowing)
		setPtr(variables, "airingNotifications", req.AiringNotifications)
		if len(req.NotificationOptions) > 0 {
			notifOpts := make([]map[string]any, 0, len(req.NotificationOptions))
			for _, opt := range req.NotificationOptions {
				if opt == nil || opt.Type == "" {
					continue
				}
				notifOpts = append(notifOpts, map[string]any{
					"type":    opt.Type,
					"enabled": opt.Enabled,
				})
			}
			if len(notifOpts) > 0 {
				variables["notificationOptions"] = notifOpts
			}
		}
		setPtr(variables, "timezone", req.Timezone)
		setPtr(variables, "activityMergeTime", req.ActivityMergeTime)
		setPtr(variables, "about", req.About)
		if len(variables) == 0 {
			return nil
		}
		if req.About != nil {
			variables["includeAbout"] = true
		}
		data, err := executeGraphQL[models.UpdateUserDTO](tk, updateUserOptionsMutation, variables)
		if err != nil {
			return err
		}
		if data.UpdateUser.About != nil {
			about := *data.UpdateUser.About
			resp.About = &about
		} else if req.About != nil {
			empty := ""
			resp.About = &empty
		}
		if data.UpdateUser.Options != nil {
			resp.TitleLanguage = data.UpdateUser.Options.TitleLanguage
			resp.StaffNameLanguage = data.UpdateUser.Options.StaffNameLanguage
			displayAdult := data.UpdateUser.Options.DisplayAdultContent
			resp.DisplayAdultContent = &displayAdult
			includeAdultInSearch := data.UpdateUser.Options.IncludeAdultContentInSearch
			resp.IncludeAdultContentInSearch = &includeAdultInSearch
			displayAdultActivities := data.UpdateUser.Options.DisplayAdultActivities
			resp.DisplayAdultActivities = &displayAdultActivities
			restrictMessages := data.UpdateUser.Options.RestrictMessagesToFollowing
			resp.RestrictMessagesToFollowing = &restrictMessages
			if data.UpdateUser.Options.AiringNotifications != nil {
				airing := *data.UpdateUser.Options.AiringNotifications
				resp.AiringNotifications = &airing
			}
			if len(data.UpdateUser.Options.NotificationOptions) > 0 {
				resp.NotificationOptions = models.NotificationOptionsToProto(data.UpdateUser.Options.NotificationOptions)
			}
			if data.UpdateUser.Options.Timezone != nil {
				tz := *data.UpdateUser.Options.Timezone
				resp.Timezone = &tz
			}
			if data.UpdateUser.Options.ActivityMergeTime != nil {
				amt := *data.UpdateUser.Options.ActivityMergeTime
				resp.ActivityMergeTime = &amt
			}
		}
		return nil
	})
}
