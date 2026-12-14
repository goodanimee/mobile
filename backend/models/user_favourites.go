package models

import pb "goodanime-backend/proto"

// FavouriteConnectionDTO represents a paginated favourites connection for items of type T.
type FavouriteConnectionDTO[T any] struct {
	PageInfo PageInfo `json:"pageInfo"`
	Nodes    []*T     `json:"nodes"`
}

func mapFavouriteConnection[T any, P any](
	c *FavouriteConnectionDTO[T],
	mapNode func(*T) *P,
) (*pb.PageInfo, int32, []*P) {
	nodes := MapPtrProto(c.Nodes, mapNode)
	total := c.PageInfo.Total
	if total < int32(len(nodes)) {
		total = int32(len(nodes))
	}
	return c.PageInfo.ToProto(), total, nodes
}

func toFavouriteMediaConnection(c *FavouriteConnectionDTO[MediaMin]) *pb.FavouriteMediaConnection {
	if c == nil {
		return nil
	}
	pageInfo, total, nodes := mapFavouriteConnection(c, (*MediaMin).ToProto)
	return &pb.FavouriteMediaConnection{
		PageInfo: pageInfo,
		Total:    total,
		Nodes:    nodes,
	}
}

func toFavouriteCharacterConnection(c *FavouriteConnectionDTO[Character]) *pb.FavouriteCharacterConnection {
	if c == nil {
		return nil
	}
	pageInfo, total, nodes := mapFavouriteConnection(c, (*Character).ToProto)
	return &pb.FavouriteCharacterConnection{
		PageInfo: pageInfo,
		Total:    total,
		Nodes:    nodes,
	}
}

func toFavouriteStaffConnection(c *FavouriteConnectionDTO[Staff]) *pb.FavouriteStaffConnection {
	if c == nil {
		return nil
	}
	pageInfo, total, nodes := mapFavouriteConnection(c, (*Staff).ToProto)
	return &pb.FavouriteStaffConnection{
		PageInfo: pageInfo,
		Total:    total,
		Nodes:    nodes,
	}
}

func toFavouriteStudioConnection(c *FavouriteConnectionDTO[Studio]) *pb.FavouriteStudioConnection {
	if c == nil {
		return nil
	}
	pageInfo, total, nodes := mapFavouriteConnection(c, (*Studio).ToProto)
	return &pb.FavouriteStudioConnection{
		PageInfo: pageInfo,
		Total:    total,
		Nodes:    nodes,
	}
}

// UserFavouritesDataDTO represents the nested favourites container on a User.
type UserFavouritesDataDTO struct {
	Anime      *FavouriteConnectionDTO[MediaMin]  `json:"anime"`
	Manga      *FavouriteConnectionDTO[MediaMin]  `json:"manga"`
	Characters *FavouriteConnectionDTO[Character] `json:"characters"`
	Staff      *FavouriteConnectionDTO[Staff]     `json:"staff"`
	Studios    *FavouriteConnectionDTO[Studio]    `json:"studios"`
}

// ToProto converts UserFavouritesDataDTO to its protobuf representation.
func (f *UserFavouritesDataDTO) ToProto() *pb.UserFavourites {
	if f == nil {
		return nil
	}
	return &pb.UserFavourites{
		Anime:      toFavouriteMediaConnection(f.Anime),
		Manga:      toFavouriteMediaConnection(f.Manga),
		Characters: toFavouriteCharacterConnection(f.Characters),
		Staff:      toFavouriteStaffConnection(f.Staff),
		Studios:    toFavouriteStudioConnection(f.Studios),
	}
}

// UserFavouritesDTO represents the GraphQL response payload for user favourites queries.
type UserFavouritesDTO struct {
	User *struct {
		Favourites *UserFavouritesDataDTO `json:"favourites"`
	} `json:"User"`
}

// ToProto converts UserFavouritesDTO to its protobuf representation.
func (u *UserFavouritesDTO) ToProto() *pb.UserFavourites {
	if u == nil || u.User == nil {
		return nil
	}
	return u.User.Favourites.ToProto()
}
