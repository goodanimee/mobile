package models

import pb "goodanime-backend/proto"

// TaxonomyDTO represents the combined GenreCollection and MediaTagCollection response.
type TaxonomyDTO struct {
	GenreCollection    []string   `json:"GenreCollection"`
	MediaTagCollection []MediaTag `json:"MediaTagCollection"`
}

// WriteProto populates a FetchTaxonomyResponse from TaxonomyDTO.
func (t *TaxonomyDTO) WriteProto(res *pb.FetchTaxonomyResponse) {
	if t == nil || res == nil {
		return
	}
	res.Genres = t.GenreCollection
	res.Tags = MapProto(t.MediaTagCollection, (*MediaTag).ToProto)
}
