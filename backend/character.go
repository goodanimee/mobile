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

//go:embed graphql/character_details.graphql
var characterDetailsQuery string

//go:embed graphql/toggle_favourite_character.graphql
var toggleFavouriteCharacterMutation string

// FetchCharacterDetails fetches details of a character by its ID.
//
//export FetchCharacterDetails
func FetchCharacterDetails(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.FetchCharacterDetailsRequest, resp *pb.FetchCharacterDetailsResponse) error {
		variables := map[string]any{
			"characterId": req.CharacterId,
			"mediaPage":   req.Page,
		}
		data, err := executeGraphQL[models.CharacterDTO](tk, characterDetailsQuery, variables)
		if err != nil {
			return err
		}
		resp.Character = data.Character.ToProto()
		return nil
	})
}

// ToggleFavouriteCharacter toggles the favourite status of a character.
//
//export ToggleFavouriteCharacter
func ToggleFavouriteCharacter(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return toggleEntityFavourite(
		reqPtr, reqLen, token, outLen,
		toggleFavouriteCharacterMutation, "id",
		func(req *pb.ToggleFavouriteCharacterRequest) int32 { return req.CharacterId },
		func(resp *pb.ToggleFavouriteCharacterResponse, id int32) { resp.CharacterId = id },
	)
}
