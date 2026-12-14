package models

import pb "goodanime-backend/proto"

// NotificationThreadDTO represents a forum thread attached to a notification.
type NotificationThreadDTO struct {
	ID      int32  `json:"id"`
	Title   string `json:"title"`
	SiteURL string `json:"siteUrl"`
}

// ToProto converts NotificationThreadDTO to its protobuf representation.
func (t *NotificationThreadDTO) ToProto() *pb.NotificationThread {
	if t == nil {
		return nil
	}
	return &pb.NotificationThread{
		Id:      t.ID,
		Title:   t.Title,
		SiteUrl: t.SiteURL,
	}
}

// NotificationCommentDTO represents a thread comment attached to a notification.
type NotificationCommentDTO struct {
	ID      int32  `json:"id"`
	SiteURL string `json:"siteUrl"`
}

// NotificationDTO represents a union notification entry returned by AniList.
type NotificationDTO struct {
	ID                 int32                   `json:"id"`
	Type               string                  `json:"type"`
	CreatedAt          int32                   `json:"createdAt"`
	Context            string                  `json:"context"`
	Contexts           []string                `json:"contexts"`
	Reason             string                  `json:"reason"`
	Status             string                  `json:"status"`
	Notes              string                  `json:"notes"`
	Episode            int32                   `json:"episode"`
	Pending            bool                    `json:"pending"`
	UserID             int32                   `json:"userId"`
	ActivityID         int32                   `json:"activityId"`
	CommentID          int32                   `json:"commentId"`
	ThreadID           int32                   `json:"threadId"`
	MediaID            int32                   `json:"mediaId"`
	AnimeID            int32                   `json:"animeId"`
	SubmittedTitle     string                  `json:"submittedTitle"`
	DeletedMediaTitle  string                  `json:"deletedMediaTitle"`
	DeletedMediaTitles []string                `json:"deletedMediaTitles"`
	User               *UserActivityUserDTO    `json:"user"`
	Media              *MediaMin               `json:"media"`
	Staff              *StaffMin               `json:"staff"`
	Character          *CharacterMin           `json:"character"`
	Thread             *NotificationThreadDTO  `json:"thread"`
	Comment            *NotificationCommentDTO `json:"comment"`
}

// ToProto converts NotificationDTO to its protobuf representation.
func (n *NotificationDTO) ToProto() *pb.NotificationItem {
	if n == nil || n.ID <= 0 {
		return nil
	}
	var commentSiteURL string
	if n.Comment != nil {
		commentSiteURL = n.Comment.SiteURL
	}
	return &pb.NotificationItem{
		Id:                 n.ID,
		Type:               n.Type,
		CreatedAt:          n.CreatedAt,
		Context:            n.Context,
		Contexts:           n.Contexts,
		Reason:             n.Reason,
		Status:             n.Status,
		Notes:              n.Notes,
		Episode:            n.Episode,
		Pending:            n.Pending,
		UserId:             n.UserID,
		ActivityId:         n.ActivityID,
		CommentId:          n.CommentID,
		ThreadId:           n.ThreadID,
		MediaId:            n.MediaID,
		AnimeId:            n.AnimeID,
		SubmittedTitle:     n.SubmittedTitle,
		DeletedMediaTitle:  n.DeletedMediaTitle,
		DeletedMediaTitles: n.DeletedMediaTitles,
		User:               n.User.ToProto(),
		Media:              n.Media.ToProto(),
		Staff:              n.Staff.ToProto(),
		Character:          n.Character.ToProto(),
		Thread:             n.Thread.ToProto(),
		CommentSiteUrl:     commentSiteURL,
	}
}

// NotificationsPageDTO represents the paginated GraphQL response for notifications.
type NotificationsPageDTO struct {
	Page struct {
		PageInfo      PageInfo          `json:"pageInfo"`
		Notifications []NotificationDTO `json:"notifications"`
	} `json:"Page"`
}

// ToProto converts NotificationsPageDTO to protobuf page info and notification items.
func (p *NotificationsPageDTO) ToProto() (*pb.PageInfo, []*pb.NotificationItem) {
	if p == nil {
		return nil, nil
	}
	return p.Page.PageInfo.ToProto(), MapProto(p.Page.Notifications, (*NotificationDTO).ToProto)
}

// UnreadNotificationCountDTO represents the GraphQL response for unread notification count.
type UnreadNotificationCountDTO struct {
	Viewer struct {
		UnreadNotificationCount int32 `json:"unreadNotificationCount"`
	} `json:"Viewer"`
}

// FollowRequestUserDTO represents the user status returned by follow request mutations.
type FollowRequestUserDTO struct {
	ID         int32 `json:"id"`
	IsFollower bool  `json:"isFollower"`
}

// FollowRequestActionDTO represents the GraphQL response for follow request mutations.
type FollowRequestActionDTO struct {
	ApproveFollowRequest *FollowRequestUserDTO `json:"ApproveFollowRequest"`
	DeclineFollowRequest *FollowRequestUserDTO `json:"DeclineFollowRequest"`
}
