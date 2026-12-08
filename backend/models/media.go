package models

import pb "goodanime-backend/proto"

// ToProto converts Media to its protobuf representation.
func (m *Media) ToProto() *pb.Media {
	if m == nil {
		return nil
	}
	res := &pb.Media{
		Base:              m.MediaMin.ToProto(),
		Description:       m.Description,
		BannerImage:       m.BannerImage,
		Status:            m.Status,
		Genres:            m.Genres,
		Popularity:        m.Popularity,
		Season:            m.Season,
		Trailer:           m.Trailer.ToProto(),
		MediaListEntry:    m.MediaListEntry.ToProto(),
		Studios:           m.Studios.ToProto(),
		Staff:             m.Staff.ToProto(),
		NextAiringEpisode: m.NextAiringEpisode.ToProto(),
		Characters:        m.Characters.ToProto(),
		Relations:         m.Relations.ToProto(),
		Recommendations:   m.Recommendations.ToProto(),
		Stats:             m.Stats.ToProto(),
		Trends:            m.Trends.ToProto(),
		MeanScore:         m.MeanScore,
		Favourites:        m.Favourites,
		Synonyms:          m.Synonyms,
		Reviews:           m.Reviews.ToProto(),
		SeasonYear:        m.SeasonYear,
		Tags:              MapProto(m.Tags, (*MediaTag).ToProto),
		ExternalLinks:     MapProto(m.ExternalLinks, (*ExternalLink).ToProto),
		StreamingEpisodes: MapProto(m.StreamingEpisodes, (*StreamingEpisode).ToProto),
		Rankings:          MapProto(m.Rankings, (*MediaRank).ToProto),
	}

	return res
}

// Media represents the core media domain model
type Media struct {
	MediaMin
	Description       string                   `json:"description"`
	BannerImage       string                   `json:"bannerImage"`
	Status            string                   `json:"status"`
	Genres            []string                 `json:"genres"`
	Popularity        int32                    `json:"popularity"`
	Season            string                   `json:"season"`
	Trailer           *Trailer                 `json:"trailer"`
	MediaListEntry    *MediaListEntry          `json:"mediaListEntry"`
	Studios           *StudioConnection        `json:"studios"`
	Tags              []MediaTag               `json:"tags"`
	ExternalLinks     []ExternalLink           `json:"externalLinks"`
	StreamingEpisodes []StreamingEpisode       `json:"streamingEpisodes"`
	Staff             StaffConnection          `json:"staff"`
	NextAiringEpisode *AiringSchedule          `json:"nextAiringEpisode"`
	Characters        CharacterConnection      `json:"characters"`
	Relations         MediaConnection          `json:"relations"`
	Recommendations   RecommendationConnection `json:"recommendations"`
	Rankings          []MediaRank              `json:"rankings"`
	Stats             MediaStats               `json:"stats"`
	Trends            MediaTrendConnection     `json:"trends"`
	Reviews           ReviewConnection         `json:"reviews"`
	MeanScore         *int32                   `json:"meanScore"`
	Favourites        *int32                   `json:"favourites"`
	Synonyms          []string                 `json:"synonyms"`
	SeasonYear        *int32                   `json:"seasonYear"`
}

// MediaDTO represents the DTO for a media query
type MediaDTO struct {
	Media Media `json:"Media"`
}

// ToggleFavouriteNode represents a media ID and favourite status returned by ToggleFavourite.
type ToggleFavouriteNode struct {
	ID          int32 `json:"id"`
	IsFavourite bool  `json:"isFavourite"`
}

// ToggleFavouriteDTO represents the DTO for anime or manga favourite toggle mutations.
type ToggleFavouriteDTO struct {
	ToggleFavourite struct {
		Anime struct {
			Nodes []ToggleFavouriteNode `json:"nodes"`
		} `json:"anime"`
		Manga struct {
			Nodes []ToggleFavouriteNode `json:"nodes"`
		} `json:"manga"`
	} `json:"ToggleFavourite"`
}
