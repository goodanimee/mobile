package models

import (
	"encoding/json"
	"testing"
)

func TestHomeDiscoveryDTOToProtoMapsCurrentSeasonAnime(t *testing.T) {
	payload := `{
		"currentSeasonAnime": {
			"pageInfo": {"currentPage": 1, "hasNextPage": true},
			"media": [
				{
					"id": 101,
					"type": "ANIME",
					"title": {"userPreferred": "Seasonal Hit"}
				}
			]
		}
	}`

	var dto HomeDiscoveryDTO
	if err := json.Unmarshal([]byte(payload), &dto); err != nil {
		t.Fatalf("failed to unmarshal HomeDiscoveryDTO: %v", err)
	}

	pbResp := dto.ToProto(nil)
	if !pbResp.CurrentSeasonAnimeHasNextPage {
		t.Fatal("expected CurrentSeasonAnimeHasNextPage to be true")
	}
	if len(pbResp.CurrentSeasonAnime) != 1 {
		t.Fatalf("expected 1 currentSeasonAnime item, got %d", len(pbResp.CurrentSeasonAnime))
	}
	if pbResp.CurrentSeasonAnime[0].Id != 101 {
		t.Fatalf("expected media ID 101, got %d", pbResp.CurrentSeasonAnime[0].Id)
	}
}
