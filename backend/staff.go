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

//go:embed graphql/staff_details.graphql
var staffDetailsQuery string

//go:embed graphql/toggle_favourite_staff.graphql
var toggleFavouriteStaffMutation string

// FetchStaffDetails fetches details of a staff member by its ID.
//
//export FetchStaffDetails
func FetchStaffDetails(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchStaffDetailsRequest, resp *pb.FetchStaffDetailsResponse) error {
		variables := map[string]any{
			"id":                 req.StaffId,
			"characterMediaPage": req.CharacterMediaPage,
			"staffMediaPage":     req.StaffMediaPage,
		}
		data, err := executeGraphQL[models.StaffDTO](tk, staffDetailsQuery, variables)
		if err != nil {
			return err
		}
		resp.Staff = data.Staff.ToProto()
		return nil
	})
}

// ToggleFavouriteStaff toggles the favourite status of a staff member.
//
//export ToggleFavouriteStaff
func ToggleFavouriteStaff(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return toggleEntityFavourite(
		reqPtr, reqLen, token, outLen,
		toggleFavouriteStaffMutation, "id",
		func(req *pb.ToggleFavouriteStaffRequest) int32 { return req.StaffId },
		func(resp *pb.ToggleFavouriteStaffResponse, id int32) { resp.StaffId = id },
	)
}
