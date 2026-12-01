package models

import (
	"encoding/json"
	"testing"
)

func TestTaxonomyDTO_ToProto_Nil(t *testing.T) {
	var dto *TaxonomyDTO
	pbResp := dto.ToProto()
	if pbResp == nil {
		t.Fatal("expected non-nil FetchTaxonomyResponse for nil TaxonomyDTO")
	}
	if len(pbResp.Genres) != 0 || len(pbResp.Tags) != 0 || pbResp.Error != "" {
		t.Errorf("expected empty FetchTaxonomyResponse, got %+v", pbResp)
	}
}

func TestTaxonomyDTO_UnmarshalAndToProto(t *testing.T) {
	jsonData := `{
		"GenreCollection": ["Action", "Drama"],
		"MediaTagCollection": [
			{
				"id": 10,
				"name": "Time Travel",
				"isGeneralSpoiler": false,
				"isMediaSpoiler": true,
				"rank": 85
			},
			{
				"id": 20,
				"name": "Psychological",
				"isGeneralSpoiler": true,
				"isMediaSpoiler": false,
				"rank": 90
			}
		]
	}`

	var dto TaxonomyDTO
	if err := json.Unmarshal([]byte(jsonData), &dto); err != nil {
		t.Fatalf("failed to unmarshal TaxonomyDTO: %v", err)
	}

	pbResp := dto.ToProto()
	if pbResp == nil {
		t.Fatal("expected non-nil FetchTaxonomyResponse")
	}
	if len(pbResp.Genres) != 2 || pbResp.Genres[0] != "Action" || pbResp.Genres[1] != "Drama" {
		t.Errorf("unexpected genres: %+v", pbResp.Genres)
	}
	if len(pbResp.Tags) != 2 {
		t.Fatalf("expected 2 tags, got %d", len(pbResp.Tags))
	}
	if pbResp.Tags[0].Id != 10 || pbResp.Tags[0].Name != "Time Travel" || pbResp.Tags[0].IsGeneralSpoiler || !pbResp.Tags[0].IsMediaSpoiler || pbResp.Tags[0].Rank != 85 {
		t.Errorf("unexpected first tag: %+v", pbResp.Tags[0])
	}
	if pbResp.Tags[1].Id != 20 || pbResp.Tags[1].Name != "Psychological" || !pbResp.Tags[1].IsGeneralSpoiler || pbResp.Tags[1].IsMediaSpoiler || pbResp.Tags[1].Rank != 90 {
		t.Errorf("unexpected second tag: %+v", pbResp.Tags[1])
	}
}
