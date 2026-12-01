package models

import pb "goodanime-backend/proto"

// GenreCollectionDTO represents the response containing GenreCollection.
type GenreCollectionDTO struct {
	GenreCollection []string `json:"GenreCollection"`
}

// MediaTagCollectionDTO represents the response containing MediaTagCollection.
type MediaTagCollectionDTO struct {
	MediaTagCollection []MediaTag `json:"MediaTagCollection"`
}

// TaxonomyDTO represents the combined GenreCollection and MediaTagCollection response.
type TaxonomyDTO struct {
	GenreCollection    []string   `json:"GenreCollection"`
	MediaTagCollection []MediaTag `json:"MediaTagCollection"`
}

// ToProto converts TaxonomyDTO to its protobuf representation.
func (t *TaxonomyDTO) ToProto() *pb.FetchTaxonomyResponse {
	if t == nil {
		return &pb.FetchTaxonomyResponse{}
	}
	res := &pb.FetchTaxonomyResponse{
		Genres: t.GenreCollection,
	}
	for _, tag := range t.MediaTagCollection {
		res.Tags = append(res.Tags, tag.ToProto())
	}
	return res
}
