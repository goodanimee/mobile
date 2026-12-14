package main

import (
	"testing"

	pb "goodanime-backend/proto"
)

func TestBuildHomeDiscoveryVariablesIsAdult(t *testing.T) {
	t.Run("omits isAdult when true", func(t *testing.T) {
		vars := buildHomeDiscoveryVariables(&pb.GetHomeDiscoveryRequest{
			IsAdult: true,
		})
		if _, exists := vars["isAdult"]; exists {
			t.Fatalf("expected isAdult to be omitted, got %v", vars["isAdult"])
		}
	})

	t.Run("sets isAdult to false when false", func(t *testing.T) {
		vars := buildHomeDiscoveryVariables(&pb.GetHomeDiscoveryRequest{
			IsAdult: false,
		})
		val, exists := vars["isAdult"]
		if !exists {
			t.Fatal("expected isAdult to be set")
		}
		b, ok := val.(bool)
		if !ok || b {
			t.Fatalf("expected isAdult to be false, got %v", val)
		}
	})
}

func TestBuildDiscoverySectionPageVariablesIsAdult(t *testing.T) {
	t.Run("omits isAdult when true", func(t *testing.T) {
		vars, err := buildDiscoverySectionPageVariables(&pb.GetDiscoverySectionPageRequest{
			Section: "trending_anime",
			Page:    1,
			PerPage: 15,
			IsAdult: true,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		if _, exists := vars["isAdult"]; exists {
			t.Fatalf("expected isAdult to be omitted, got %v", vars["isAdult"])
		}
	})

	t.Run("sets isAdult to false when false", func(t *testing.T) {
		vars, err := buildDiscoverySectionPageVariables(&pb.GetDiscoverySectionPageRequest{
			Section: "trending_anime",
			Page:    1,
			PerPage: 15,
			IsAdult: false,
		})
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}
		val, exists := vars["isAdult"]
		if !exists {
			t.Fatal("expected isAdult to be set")
		}
		b, ok := val.(bool)
		if !ok || b {
			t.Fatalf("expected isAdult to be false, got %v", val)
		}
	})
}
