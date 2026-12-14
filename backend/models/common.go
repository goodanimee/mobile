// Package models provides models for goodanime backend.
package models

import pb "goodanime-backend/proto"

// ToProto converts FuzzyDate to its protobuf representation.
func (f *FuzzyDate) ToProto() *pb.FuzzyDate {
	if f == nil {
		return nil
	}
	return &pb.FuzzyDate{
		Year:  f.Year,
		Month: f.Month,
		Day:   f.Day,
	}
}

// ToProto converts PageInfo to its protobuf representation.
func (p *PageInfo) ToProto() *pb.PageInfo {
	if p == nil {
		return nil
	}
	return &pb.PageInfo{
		CurrentPage: p.CurrentPage,
		HasNextPage: p.HasNextPage,
	}
}

// ToProto converts MediaListStatus to its protobuf representation.
func (s *MediaListStatus) ToProto() *pb.MediaListStatus {
	if s == nil {
		return nil
	}
	status := pb.MediaListStatus_MEDIA_LIST_STATUS_UNSPECIFIED
	switch *s {
	case MediaListStatusCurrent:
		status = pb.MediaListStatus_MEDIA_LIST_STATUS_CURRENT
	case MediaListStatusPlanning:
		status = pb.MediaListStatus_MEDIA_LIST_STATUS_PLANNING
	case MediaListStatusCompleted:
		status = pb.MediaListStatus_MEDIA_LIST_STATUS_COMPLETED
	case MediaListStatusDropped:
		status = pb.MediaListStatus_MEDIA_LIST_STATUS_DROPPED
	case MediaListStatusPaused:
		status = pb.MediaListStatus_MEDIA_LIST_STATUS_PAUSED
	case MediaListStatusRepeating:
		status = pb.MediaListStatus_MEDIA_LIST_STATUS_REPEATING
	}
	return &status
}

// GraphQLQuery represents a GraphQL query and its variables
type GraphQLQuery struct {
	Query     string         `json:"query"`
	Variables map[string]any `json:"variables"`
}

// GraphQLError represents an error returned by the GraphQL API
type GraphQLError struct {
	Message    string         `json:"message"`
	Validation map[string]any `json:"validation,omitempty"`
}

// GraphQLResponse represents a generic GraphQL response
type GraphQLResponse[T any] struct {
	Data   T              `json:"data"`
	Errors []GraphQLError `json:"errors"`
}

// FuzzyDate represents a date with optional day, month, and year
type FuzzyDate struct {
	Day   *int32 `json:"day"`
	Month *int32 `json:"month"`
	Year  *int32 `json:"year"`
}

// PageInfo contains pagination information
type PageInfo struct {
	HasNextPage bool  `json:"hasNextPage"`
	CurrentPage int32 `json:"currentPage"`
	Total       int32 `json:"total"`
}

// UserAvatar represents a user avatar with large and medium URLs.
type UserAvatar struct {
	Large  string `json:"large"`
	Medium string `json:"medium"`
}

// ToProto converts UserAvatar to its protobuf representation.
func (a *UserAvatar) ToProto() *pb.UserAvatar {
	if a == nil {
		return nil
	}
	return &pb.UserAvatar{
		Large:  a.Large,
		Medium: a.Medium,
	}
}

// MediaPageDTO represents a paginated GraphQL Page of minimal media items.
type MediaPageDTO struct {
	PageInfo PageInfo   `json:"pageInfo"`
	Media    []MediaMin `json:"media"`
}

// MapProto converts a slice of value DTOs using fn, skipping nil results.
func MapProto[T any, P any](items []T, fn func(*T) *P) []*P {
	if len(items) == 0 {
		return nil
	}
	res := make([]*P, 0, len(items))
	for i := range items {
		if p := fn(&items[i]); p != nil {
			res = append(res, p)
		}
	}
	return res
}

// MapPtrProto converts a slice of pointer DTOs using fn, skipping nil results.
func MapPtrProto[T any, P any](items []*T, fn func(*T) *P) []*P {
	if len(items) == 0 {
		return nil
	}
	res := make([]*P, 0, len(items))
	for _, item := range items {
		if p := fn(item); p != nil {
			res = append(res, p)
		}
	}
	return res
}

// DeletedDTO represents the GraphQL Deleted response object.
type DeletedDTO struct {
	Deleted bool `json:"deleted"`
}

// MediaListStatus represents the status of a media list entry
type MediaListStatus string

const (
	// MediaListStatusCurrent represents current status.
	MediaListStatusCurrent MediaListStatus = "CURRENT"
	// MediaListStatusPlanning represents planning status.
	MediaListStatusPlanning MediaListStatus = "PLANNING"
	// MediaListStatusCompleted represents completed status.
	MediaListStatusCompleted MediaListStatus = "COMPLETED"
	// MediaListStatusDropped represents dropped status.
	MediaListStatusDropped MediaListStatus = "DROPPED"
	// MediaListStatusPaused represents paused status.
	MediaListStatusPaused MediaListStatus = "PAUSED"
	// MediaListStatusRepeating represents repeating status.
	MediaListStatusRepeating MediaListStatus = "REPEATING"
)
