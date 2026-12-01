package main

import (
	"slices"
	"testing"

	pb "goodanime-backend/proto"
)

func TestBuildActivityFeedVariablesDefaults(t *testing.T) {
	vars := buildActivityFeedVariables(&pb.GetActivityFeedRequest{
		Page:        0,
		PerPage:     -5,
		IsFollowing: false,
		HasReplies:  false,
	})

	if got, ok := vars["page"].(int32); !ok || got != 1 {
		t.Fatalf("expected page 1, got %v", vars["page"])
	}
	if got, ok := vars["perPage"].(int32); !ok || got != 25 {
		t.Fatalf("expected perPage 25, got %v", vars["perPage"])
	}
	if _, exists := vars["isFollowing"]; exists {
		t.Fatalf("expected isFollowing to be omitted when false, got %v", vars["isFollowing"])
	}
	if _, exists := vars["hasReplies"]; exists {
		t.Fatalf("expected hasReplies to be omitted when false, got %v", vars["hasReplies"])
	}
	gotTypes, ok := vars["types"].([]string)
	wantTypes := []string{"TEXT", "ANIME_LIST", "MANGA_LIST"}
	if !ok || !slices.Equal(gotTypes, wantTypes) {
		t.Fatalf("expected default types %v, got %v", wantTypes, vars["types"])
	}
}

func TestBuildActivityFeedVariablesExplicitFilters(t *testing.T) {
	vars := buildActivityFeedVariables(&pb.GetActivityFeedRequest{
		Page:        3,
		PerPage:     100,
		IsFollowing: true,
		HasReplies:  true,
		TypeIn:      []string{"TEXT"},
	})

	if got, ok := vars["page"].(int32); !ok || got != 3 {
		t.Fatalf("expected page 3, got %v", vars["page"])
	}
	if got, ok := vars["perPage"].(int32); !ok || got != 50 {
		t.Fatalf("expected perPage capped at 50, got %v", vars["perPage"])
	}
	if got, ok := vars["isFollowing"].(bool); !ok || !got {
		t.Fatalf("expected isFollowing true, got %v", vars["isFollowing"])
	}
	if got, ok := vars["hasReplies"].(bool); !ok || !got {
		t.Fatalf("expected hasReplies true, got %v", vars["hasReplies"])
	}
	gotTypes, ok := vars["types"].([]string)
	wantTypes := []string{"TEXT"}
	if !ok || !slices.Equal(gotTypes, wantTypes) {
		t.Fatalf("expected explicit types %v, got %v", wantTypes, vars["types"])
	}
}
