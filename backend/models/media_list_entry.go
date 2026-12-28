package models

import (
	"sort"

	pb "goodanime-backend/proto"
)

// ToProto converts MediaListEntry to its protobuf representation.
func (e *MediaListEntry) ToProto() *pb.MediaListEntry {
	if e == nil {
		return nil
	}

	var customLists []string
	for name, enabled := range e.CustomLists {
		if enabled {
			customLists = append(customLists, name)
		}
	}
	sort.Strings(customLists)

	return &pb.MediaListEntry{
		Id:                    e.ID,
		Status:                e.Status.ToProto(),
		Progress:              e.Progress,
		Score:                 e.Score,
		Repeat:                e.Repeat,
		StartedAt:             e.StartedAt.ToProto(),
		CompletedAt:           e.CompletedAt.ToProto(),
		ProgressVolumes:       e.ProgressVolumes,
		Private:               e.Private,
		HiddenFromStatusLists: e.HiddenFromStatusLists,
		CustomLists:           customLists,
		Notes:                 e.Notes,
		UpdatedAt:             e.UpdatedAt,
	}
}

// MediaListEntry represents a media list entry
type MediaListEntry struct {
	ID                    int32            `json:"id"`
	Status                *MediaListStatus `json:"status"`
	Progress              int32            `json:"progress"`
	Score                 float64          `json:"score"`
	Repeat                int32            `json:"repeat"`
	StartedAt             FuzzyDate        `json:"startedAt"`
	CompletedAt           FuzzyDate        `json:"completedAt"`
	ProgressVolumes       int32            `json:"progressVolumes"`
	Private               bool             `json:"private"`
	HiddenFromStatusLists bool             `json:"hiddenFromStatusLists"`
	CustomLists           map[string]bool  `json:"customLists"`
	Notes                 string           `json:"notes"`
	UpdatedAt             int32            `json:"updatedAt"`
}

// SaveMediaListEntryDTO represents the DTO for saving a list entry
type SaveMediaListEntryDTO struct {
	SaveMediaListEntry MediaListEntry `json:"SaveMediaListEntry"`
}

// DeleteMediaListEntryDTO represents the DTO for deleting a list entry
type DeleteMediaListEntryDTO struct {
	DeleteMediaListEntry DeletedDTO `json:"DeleteMediaListEntry"`
}
