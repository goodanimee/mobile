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

//go:embed graphql/taxonomy.graphql
var taxonomyQuery string

// FetchTaxonomy returns all media genres and tags from AniList.
//
//export FetchTaxonomy
func FetchTaxonomy(token *C.char, outLen *C.int) *C.uint8_t {
	return handleTokenFFI(token, outLen, func(tk string, resp *pb.FetchTaxonomyResponse) error {
		data, err := executeGraphQL[models.TaxonomyDTO](tk, taxonomyQuery, nil)
		if err != nil {
			return err
		}
		data.WriteProto(resp)
		return nil
	})
}
