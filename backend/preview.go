package main

/*
#include <stdlib.h>
#include <stdint.h>
*/
import "C"

import (
	"goodanime-backend/models"
	pb "goodanime-backend/proto"
)

// ResolveAnilistPreviews resolves multiple AniList entity previews in bulk GraphQL requests.
//
//export ResolveAnilistPreviews
func ResolveAnilistPreviews(reqPtr *C.uint8_t, reqLen C.int, token *C.char, outLen *C.int) *C.uint8_t {
	return handleFFI(reqPtr, reqLen, token, outLen, func(tk string, req *pb.ResolveAnilistPreviewsRequest, resp *pb.ResolveAnilistPreviewsResponse) error {
		batches := models.BuildPreviewBatches(req)
		for _, batch := range batches {
			pages, err := executeGraphQL[map[string]models.PreviewAliasPageDTO](tk, batch.Query, batch.Variables)
			if err != nil {
				return err
			}
			if pages != nil {
				models.MergePreviewBatchData(batch.Aliases, *pages, resp)
			}
		}
		return nil
	})
}
