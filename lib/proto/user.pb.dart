// This is a generated file - do not edit.
//
// Generated from user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'common.pb.dart' as $1;
import 'media_character.pb.dart' as $2;
import 'media_min.pb.dart' as $0;
import 'media_staff.pb.dart' as $3;
import 'media_studio.pb.dart' as $4;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class UserAvatar extends $pb.GeneratedMessage {
  factory UserAvatar({
    $core.String? large,
    $core.String? medium,
  }) {
    final result = UserAvatar._();
    if (large != null) result.large = large;
    if (medium != null) result.medium = medium;
    return result;
  }

  UserAvatar._();

  factory UserAvatar.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserAvatar()..mergeFromBuffer(data, registry);
  factory UserAvatar.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserAvatar()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserAvatar',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserAvatar.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'large')
    ..aOS(2, _omitFieldNames ? '' : 'medium')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserAvatar clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserAvatar copyWith(void Function(UserAvatar) updates) =>
      super.copyWith((message) => updates(message as UserAvatar)) as UserAvatar;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserAvatar() / UserAvatar.new instead')
  static UserAvatar create() => UserAvatar._();
  static $pb.GeneratedMessage $_createMessage() => UserAvatar._();
  @$core.override
  UserAvatar createEmptyInstance() => UserAvatar._();
  @$core.pragma('dart2js:noInline')
  static UserAvatar getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UserAvatar>(UserAvatar.$_createMessage);
  static UserAvatar? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get large => $_getSZ(0);
  @$pb.TagNumber(1)
  set large($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLarge() => $_has(0);
  @$pb.TagNumber(1)
  void clearLarge() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get medium => $_getSZ(1);
  @$pb.TagNumber(2)
  set medium($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMedium() => $_has(1);
  @$pb.TagNumber(2)
  void clearMedium() => $_clearField(2);
}

class UserProfile extends $pb.GeneratedMessage {
  factory UserProfile({
    $core.int? id,
    $core.String? name,
    $core.String? about,
    UserAvatar? avatar,
    $core.String? bannerImage,
    $core.bool? isFollowing,
    $core.bool? isFollower,
    $core.int? createdAt,
    $core.int? followersCount,
    $core.int? followingCount,
    $core.int? animeCount,
    $core.int? mangaCount,
    $core.bool? restrictMessagesToFollowing,
  }) {
    final result = UserProfile._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (about != null) result.about = about;
    if (avatar != null) result.avatar = avatar;
    if (bannerImage != null) result.bannerImage = bannerImage;
    if (isFollowing != null) result.isFollowing = isFollowing;
    if (isFollower != null) result.isFollower = isFollower;
    if (createdAt != null) result.createdAt = createdAt;
    if (followersCount != null) result.followersCount = followersCount;
    if (followingCount != null) result.followingCount = followingCount;
    if (animeCount != null) result.animeCount = animeCount;
    if (mangaCount != null) result.mangaCount = mangaCount;
    if (restrictMessagesToFollowing != null)
      result.restrictMessagesToFollowing = restrictMessagesToFollowing;
    return result;
  }

  UserProfile._();

  factory UserProfile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserProfile()..mergeFromBuffer(data, registry);
  factory UserProfile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserProfile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserProfile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserProfile.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'about')
    ..aOM<UserAvatar>(4, _omitFieldNames ? '' : 'avatar',
        subBuilder: UserAvatar.$_createMessage)
    ..aOS(5, _omitFieldNames ? '' : 'bannerImage')
    ..aOB(6, _omitFieldNames ? '' : 'isFollowing')
    ..aOB(7, _omitFieldNames ? '' : 'isFollower')
    ..aI(8, _omitFieldNames ? '' : 'createdAt')
    ..aI(9, _omitFieldNames ? '' : 'followersCount')
    ..aI(10, _omitFieldNames ? '' : 'followingCount')
    ..aI(11, _omitFieldNames ? '' : 'animeCount')
    ..aI(12, _omitFieldNames ? '' : 'mangaCount')
    ..aOB(13, _omitFieldNames ? '' : 'restrictMessagesToFollowing')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserProfile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserProfile copyWith(void Function(UserProfile) updates) =>
      super.copyWith((message) => updates(message as UserProfile))
          as UserProfile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserProfile() / UserProfile.new instead')
  static UserProfile create() => UserProfile._();
  static $pb.GeneratedMessage $_createMessage() => UserProfile._();
  @$core.override
  UserProfile createEmptyInstance() => UserProfile._();
  @$core.pragma('dart2js:noInline')
  static UserProfile getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserProfile>(
          UserProfile.$_createMessage);
  static UserProfile? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get about => $_getSZ(2);
  @$pb.TagNumber(3)
  set about($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAbout() => $_has(2);
  @$pb.TagNumber(3)
  void clearAbout() => $_clearField(3);

  @$pb.TagNumber(4)
  UserAvatar get avatar => $_getN(3);
  @$pb.TagNumber(4)
  set avatar(UserAvatar value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatar() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatar() => $_clearField(4);
  @$pb.TagNumber(4)
  UserAvatar ensureAvatar() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.String get bannerImage => $_getSZ(4);
  @$pb.TagNumber(5)
  set bannerImage($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBannerImage() => $_has(4);
  @$pb.TagNumber(5)
  void clearBannerImage() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isFollowing => $_getBF(5);
  @$pb.TagNumber(6)
  set isFollowing($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsFollowing() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsFollowing() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isFollower => $_getBF(6);
  @$pb.TagNumber(7)
  set isFollower($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsFollower() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsFollower() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get createdAt => $_getIZ(7);
  @$pb.TagNumber(8)
  set createdAt($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAt() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get followersCount => $_getIZ(8);
  @$pb.TagNumber(9)
  set followersCount($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasFollowersCount() => $_has(8);
  @$pb.TagNumber(9)
  void clearFollowersCount() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get followingCount => $_getIZ(9);
  @$pb.TagNumber(10)
  set followingCount($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasFollowingCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearFollowingCount() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get animeCount => $_getIZ(10);
  @$pb.TagNumber(11)
  set animeCount($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAnimeCount() => $_has(10);
  @$pb.TagNumber(11)
  void clearAnimeCount() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get mangaCount => $_getIZ(11);
  @$pb.TagNumber(12)
  set mangaCount($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasMangaCount() => $_has(11);
  @$pb.TagNumber(12)
  void clearMangaCount() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get restrictMessagesToFollowing => $_getBF(12);
  @$pb.TagNumber(13)
  set restrictMessagesToFollowing($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasRestrictMessagesToFollowing() => $_has(12);
  @$pb.TagNumber(13)
  void clearRestrictMessagesToFollowing() => $_clearField(13);
}

class UserActivityUser extends $pb.GeneratedMessage {
  factory UserActivityUser({
    $core.int? id,
    $core.String? name,
    UserAvatar? avatar,
  }) {
    final result = UserActivityUser._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (avatar != null) result.avatar = avatar;
    return result;
  }

  UserActivityUser._();

  factory UserActivityUser.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserActivityUser()..mergeFromBuffer(data, registry);
  factory UserActivityUser.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserActivityUser()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserActivityUser',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserActivityUser.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOM<UserAvatar>(3, _omitFieldNames ? '' : 'avatar',
        subBuilder: UserAvatar.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserActivityUser clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserActivityUser copyWith(void Function(UserActivityUser) updates) =>
      super.copyWith((message) => updates(message as UserActivityUser))
          as UserActivityUser;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserActivityUser() / UserActivityUser.new instead')
  static UserActivityUser create() => UserActivityUser._();
  static $pb.GeneratedMessage $_createMessage() => UserActivityUser._();
  @$core.override
  UserActivityUser createEmptyInstance() => UserActivityUser._();
  @$core.pragma('dart2js:noInline')
  static UserActivityUser getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserActivityUser>(
          UserActivityUser.$_createMessage);
  static UserActivityUser? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  UserAvatar get avatar => $_getN(2);
  @$pb.TagNumber(3)
  set avatar(UserAvatar value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasAvatar() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvatar() => $_clearField(3);
  @$pb.TagNumber(3)
  UserAvatar ensureAvatar() => $_ensure(2);
}

class UserActivity extends $pb.GeneratedMessage {
  factory UserActivity({
    $core.int? id,
    $core.String? type,
    $core.int? createdAt,
    $core.bool? isLiked,
    $core.int? likeCount,
    $core.int? replyCount,
    $core.String? status,
    $core.String? progress,
    $core.String? textHtml,
    $core.bool? isPrivate,
    UserActivityUser? user,
    UserActivityUser? recipient,
    $0.MediaMin? media,
    $core.String? textMarkdown,
  }) {
    final result = UserActivity._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (createdAt != null) result.createdAt = createdAt;
    if (isLiked != null) result.isLiked = isLiked;
    if (likeCount != null) result.likeCount = likeCount;
    if (replyCount != null) result.replyCount = replyCount;
    if (status != null) result.status = status;
    if (progress != null) result.progress = progress;
    if (textHtml != null) result.textHtml = textHtml;
    if (isPrivate != null) result.isPrivate = isPrivate;
    if (user != null) result.user = user;
    if (recipient != null) result.recipient = recipient;
    if (media != null) result.media = media;
    if (textMarkdown != null) result.textMarkdown = textMarkdown;
    return result;
  }

  UserActivity._();

  factory UserActivity.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserActivity()..mergeFromBuffer(data, registry);
  factory UserActivity.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserActivity()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserActivity',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserActivity.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aI(3, _omitFieldNames ? '' : 'createdAt')
    ..aOB(4, _omitFieldNames ? '' : 'isLiked')
    ..aI(5, _omitFieldNames ? '' : 'likeCount')
    ..aI(6, _omitFieldNames ? '' : 'replyCount')
    ..aOS(7, _omitFieldNames ? '' : 'status')
    ..aOS(8, _omitFieldNames ? '' : 'progress')
    ..aOS(9, _omitFieldNames ? '' : 'textHtml')
    ..aOB(10, _omitFieldNames ? '' : 'isPrivate')
    ..aOM<UserActivityUser>(11, _omitFieldNames ? '' : 'user',
        subBuilder: UserActivityUser.$_createMessage)
    ..aOM<UserActivityUser>(12, _omitFieldNames ? '' : 'recipient',
        subBuilder: UserActivityUser.$_createMessage)
    ..aOM<$0.MediaMin>(13, _omitFieldNames ? '' : 'media',
        subBuilder: $0.MediaMin.$_createMessage)
    ..aOS(14, _omitFieldNames ? '' : 'textMarkdown')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserActivity clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserActivity copyWith(void Function(UserActivity) updates) =>
      super.copyWith((message) => updates(message as UserActivity))
          as UserActivity;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserActivity() / UserActivity.new instead')
  static UserActivity create() => UserActivity._();
  static $pb.GeneratedMessage $_createMessage() => UserActivity._();
  @$core.override
  UserActivity createEmptyInstance() => UserActivity._();
  @$core.pragma('dart2js:noInline')
  static UserActivity getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserActivity>(
          UserActivity.$_createMessage);
  static UserActivity? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get createdAt => $_getIZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isLiked => $_getBF(3);
  @$pb.TagNumber(4)
  set isLiked($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsLiked() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsLiked() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get likeCount => $_getIZ(4);
  @$pb.TagNumber(5)
  set likeCount($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLikeCount() => $_has(4);
  @$pb.TagNumber(5)
  void clearLikeCount() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get replyCount => $_getIZ(5);
  @$pb.TagNumber(6)
  set replyCount($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReplyCount() => $_has(5);
  @$pb.TagNumber(6)
  void clearReplyCount() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get status => $_getSZ(6);
  @$pb.TagNumber(7)
  set status($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatus() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get progress => $_getSZ(7);
  @$pb.TagNumber(8)
  set progress($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasProgress() => $_has(7);
  @$pb.TagNumber(8)
  void clearProgress() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get textHtml => $_getSZ(8);
  @$pb.TagNumber(9)
  set textHtml($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTextHtml() => $_has(8);
  @$pb.TagNumber(9)
  void clearTextHtml() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get isPrivate => $_getBF(9);
  @$pb.TagNumber(10)
  set isPrivate($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasIsPrivate() => $_has(9);
  @$pb.TagNumber(10)
  void clearIsPrivate() => $_clearField(10);

  @$pb.TagNumber(11)
  UserActivityUser get user => $_getN(10);
  @$pb.TagNumber(11)
  set user(UserActivityUser value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasUser() => $_has(10);
  @$pb.TagNumber(11)
  void clearUser() => $_clearField(11);
  @$pb.TagNumber(11)
  UserActivityUser ensureUser() => $_ensure(10);

  @$pb.TagNumber(12)
  UserActivityUser get recipient => $_getN(11);
  @$pb.TagNumber(12)
  set recipient(UserActivityUser value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasRecipient() => $_has(11);
  @$pb.TagNumber(12)
  void clearRecipient() => $_clearField(12);
  @$pb.TagNumber(12)
  UserActivityUser ensureRecipient() => $_ensure(11);

  @$pb.TagNumber(13)
  $0.MediaMin get media => $_getN(12);
  @$pb.TagNumber(13)
  set media($0.MediaMin value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasMedia() => $_has(12);
  @$pb.TagNumber(13)
  void clearMedia() => $_clearField(13);
  @$pb.TagNumber(13)
  $0.MediaMin ensureMedia() => $_ensure(12);

  @$pb.TagNumber(14)
  $core.String get textMarkdown => $_getSZ(13);
  @$pb.TagNumber(14)
  set textMarkdown($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasTextMarkdown() => $_has(13);
  @$pb.TagNumber(14)
  void clearTextMarkdown() => $_clearField(14);
}

class ActivityReply extends $pb.GeneratedMessage {
  factory ActivityReply({
    $core.int? id,
    $core.int? userId,
    $core.int? activityId,
    $core.String? text,
    $core.int? createdAt,
    $core.int? likeCount,
    $core.bool? isLiked,
    UserActivityUser? user,
    $core.String? textMarkdown,
  }) {
    final result = ActivityReply._();
    if (id != null) result.id = id;
    if (userId != null) result.userId = userId;
    if (activityId != null) result.activityId = activityId;
    if (text != null) result.text = text;
    if (createdAt != null) result.createdAt = createdAt;
    if (likeCount != null) result.likeCount = likeCount;
    if (isLiked != null) result.isLiked = isLiked;
    if (user != null) result.user = user;
    if (textMarkdown != null) result.textMarkdown = textMarkdown;
    return result;
  }

  ActivityReply._();

  factory ActivityReply.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActivityReply()..mergeFromBuffer(data, registry);
  factory ActivityReply.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActivityReply()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActivityReply',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ActivityReply.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'userId')
    ..aI(3, _omitFieldNames ? '' : 'activityId')
    ..aOS(4, _omitFieldNames ? '' : 'text')
    ..aI(5, _omitFieldNames ? '' : 'createdAt')
    ..aI(6, _omitFieldNames ? '' : 'likeCount')
    ..aOB(7, _omitFieldNames ? '' : 'isLiked')
    ..aOM<UserActivityUser>(8, _omitFieldNames ? '' : 'user',
        subBuilder: UserActivityUser.$_createMessage)
    ..aOS(9, _omitFieldNames ? '' : 'textMarkdown')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivityReply clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivityReply copyWith(void Function(ActivityReply) updates) =>
      super.copyWith((message) => updates(message as ActivityReply))
          as ActivityReply;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActivityReply() / ActivityReply.new instead')
  static ActivityReply create() => ActivityReply._();
  static $pb.GeneratedMessage $_createMessage() => ActivityReply._();
  @$core.override
  ActivityReply createEmptyInstance() => ActivityReply._();
  @$core.pragma('dart2js:noInline')
  static ActivityReply getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActivityReply>(
          ActivityReply.$_createMessage);
  static ActivityReply? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get userId => $_getIZ(1);
  @$pb.TagNumber(2)
  set userId($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get activityId => $_getIZ(2);
  @$pb.TagNumber(3)
  set activityId($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasActivityId() => $_has(2);
  @$pb.TagNumber(3)
  void clearActivityId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get text => $_getSZ(3);
  @$pb.TagNumber(4)
  set text($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasText() => $_has(3);
  @$pb.TagNumber(4)
  void clearText() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get createdAt => $_getIZ(4);
  @$pb.TagNumber(5)
  set createdAt($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreatedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreatedAt() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get likeCount => $_getIZ(5);
  @$pb.TagNumber(6)
  set likeCount($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLikeCount() => $_has(5);
  @$pb.TagNumber(6)
  void clearLikeCount() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isLiked => $_getBF(6);
  @$pb.TagNumber(7)
  set isLiked($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsLiked() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsLiked() => $_clearField(7);

  @$pb.TagNumber(8)
  UserActivityUser get user => $_getN(7);
  @$pb.TagNumber(8)
  set user(UserActivityUser value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasUser() => $_has(7);
  @$pb.TagNumber(8)
  void clearUser() => $_clearField(8);
  @$pb.TagNumber(8)
  UserActivityUser ensureUser() => $_ensure(7);

  @$pb.TagNumber(9)
  $core.String get textMarkdown => $_getSZ(8);
  @$pb.TagNumber(9)
  set textMarkdown($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTextMarkdown() => $_has(8);
  @$pb.TagNumber(9)
  void clearTextMarkdown() => $_clearField(9);
}

class FavouriteMediaConnection extends $pb.GeneratedMessage {
  factory FavouriteMediaConnection({
    $1.PageInfo? pageInfo,
    $core.int? total,
    $core.Iterable<$0.MediaMin>? nodes,
  }) {
    final result = FavouriteMediaConnection._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (total != null) result.total = total;
    if (nodes != null) result.nodes.addAll(nodes);
    return result;
  }

  FavouriteMediaConnection._();

  factory FavouriteMediaConnection.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteMediaConnection()..mergeFromBuffer(data, registry);
  factory FavouriteMediaConnection.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteMediaConnection()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FavouriteMediaConnection',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FavouriteMediaConnection.$_createMessage)
    ..aOM<$1.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $1.PageInfo.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<$0.MediaMin>(3, _omitFieldNames ? '' : 'nodes',
        subBuilder: $0.MediaMin.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteMediaConnection clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteMediaConnection copyWith(
          void Function(FavouriteMediaConnection) updates) =>
      super.copyWith((message) => updates(message as FavouriteMediaConnection))
          as FavouriteMediaConnection;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FavouriteMediaConnection() / FavouriteMediaConnection.new instead')
  static FavouriteMediaConnection create() => FavouriteMediaConnection._();
  static $pb.GeneratedMessage $_createMessage() => FavouriteMediaConnection._();
  @$core.override
  FavouriteMediaConnection createEmptyInstance() =>
      FavouriteMediaConnection._();
  @$core.pragma('dart2js:noInline')
  static FavouriteMediaConnection getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FavouriteMediaConnection>(
          FavouriteMediaConnection.$_createMessage);
  static FavouriteMediaConnection? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($1.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$0.MediaMin> get nodes => $_getList(2);
}

class FavouriteCharacterConnection extends $pb.GeneratedMessage {
  factory FavouriteCharacterConnection({
    $1.PageInfo? pageInfo,
    $core.int? total,
    $core.Iterable<$2.Character>? nodes,
  }) {
    final result = FavouriteCharacterConnection._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (total != null) result.total = total;
    if (nodes != null) result.nodes.addAll(nodes);
    return result;
  }

  FavouriteCharacterConnection._();

  factory FavouriteCharacterConnection.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteCharacterConnection()..mergeFromBuffer(data, registry);
  factory FavouriteCharacterConnection.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteCharacterConnection()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FavouriteCharacterConnection',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FavouriteCharacterConnection.$_createMessage)
    ..aOM<$1.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $1.PageInfo.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<$2.Character>(3, _omitFieldNames ? '' : 'nodes',
        subBuilder: $2.Character.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteCharacterConnection clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteCharacterConnection copyWith(
          void Function(FavouriteCharacterConnection) updates) =>
      super.copyWith(
              (message) => updates(message as FavouriteCharacterConnection))
          as FavouriteCharacterConnection;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FavouriteCharacterConnection() / FavouriteCharacterConnection.new instead')
  static FavouriteCharacterConnection create() =>
      FavouriteCharacterConnection._();
  static $pb.GeneratedMessage $_createMessage() =>
      FavouriteCharacterConnection._();
  @$core.override
  FavouriteCharacterConnection createEmptyInstance() =>
      FavouriteCharacterConnection._();
  @$core.pragma('dart2js:noInline')
  static FavouriteCharacterConnection getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FavouriteCharacterConnection>(
          FavouriteCharacterConnection.$_createMessage);
  static FavouriteCharacterConnection? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($1.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$2.Character> get nodes => $_getList(2);
}

class FavouriteStaffConnection extends $pb.GeneratedMessage {
  factory FavouriteStaffConnection({
    $1.PageInfo? pageInfo,
    $core.int? total,
    $core.Iterable<$3.Staff>? nodes,
  }) {
    final result = FavouriteStaffConnection._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (total != null) result.total = total;
    if (nodes != null) result.nodes.addAll(nodes);
    return result;
  }

  FavouriteStaffConnection._();

  factory FavouriteStaffConnection.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteStaffConnection()..mergeFromBuffer(data, registry);
  factory FavouriteStaffConnection.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteStaffConnection()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FavouriteStaffConnection',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FavouriteStaffConnection.$_createMessage)
    ..aOM<$1.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $1.PageInfo.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<$3.Staff>(3, _omitFieldNames ? '' : 'nodes',
        subBuilder: $3.Staff.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteStaffConnection clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteStaffConnection copyWith(
          void Function(FavouriteStaffConnection) updates) =>
      super.copyWith((message) => updates(message as FavouriteStaffConnection))
          as FavouriteStaffConnection;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FavouriteStaffConnection() / FavouriteStaffConnection.new instead')
  static FavouriteStaffConnection create() => FavouriteStaffConnection._();
  static $pb.GeneratedMessage $_createMessage() => FavouriteStaffConnection._();
  @$core.override
  FavouriteStaffConnection createEmptyInstance() =>
      FavouriteStaffConnection._();
  @$core.pragma('dart2js:noInline')
  static FavouriteStaffConnection getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FavouriteStaffConnection>(
          FavouriteStaffConnection.$_createMessage);
  static FavouriteStaffConnection? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($1.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$3.Staff> get nodes => $_getList(2);
}

class FavouriteStudioConnection extends $pb.GeneratedMessage {
  factory FavouriteStudioConnection({
    $1.PageInfo? pageInfo,
    $core.int? total,
    $core.Iterable<$4.Studio>? nodes,
  }) {
    final result = FavouriteStudioConnection._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (total != null) result.total = total;
    if (nodes != null) result.nodes.addAll(nodes);
    return result;
  }

  FavouriteStudioConnection._();

  factory FavouriteStudioConnection.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteStudioConnection()..mergeFromBuffer(data, registry);
  factory FavouriteStudioConnection.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavouriteStudioConnection()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FavouriteStudioConnection',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FavouriteStudioConnection.$_createMessage)
    ..aOM<$1.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $1.PageInfo.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<$4.Studio>(3, _omitFieldNames ? '' : 'nodes',
        subBuilder: $4.Studio.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteStudioConnection clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavouriteStudioConnection copyWith(
          void Function(FavouriteStudioConnection) updates) =>
      super.copyWith((message) => updates(message as FavouriteStudioConnection))
          as FavouriteStudioConnection;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FavouriteStudioConnection() / FavouriteStudioConnection.new instead')
  static FavouriteStudioConnection create() => FavouriteStudioConnection._();
  static $pb.GeneratedMessage $_createMessage() =>
      FavouriteStudioConnection._();
  @$core.override
  FavouriteStudioConnection createEmptyInstance() =>
      FavouriteStudioConnection._();
  @$core.pragma('dart2js:noInline')
  static FavouriteStudioConnection getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FavouriteStudioConnection>(
          FavouriteStudioConnection.$_createMessage);
  static FavouriteStudioConnection? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($1.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$4.Studio> get nodes => $_getList(2);
}

class UserFavourites extends $pb.GeneratedMessage {
  factory UserFavourites({
    FavouriteMediaConnection? anime,
    FavouriteMediaConnection? manga,
    FavouriteCharacterConnection? characters,
    FavouriteStaffConnection? staff,
    FavouriteStudioConnection? studios,
  }) {
    final result = UserFavourites._();
    if (anime != null) result.anime = anime;
    if (manga != null) result.manga = manga;
    if (characters != null) result.characters = characters;
    if (staff != null) result.staff = staff;
    if (studios != null) result.studios = studios;
    return result;
  }

  UserFavourites._();

  factory UserFavourites.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserFavourites()..mergeFromBuffer(data, registry);
  factory UserFavourites.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserFavourites()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserFavourites',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserFavourites.$_createMessage)
    ..aOM<FavouriteMediaConnection>(1, _omitFieldNames ? '' : 'anime',
        subBuilder: FavouriteMediaConnection.$_createMessage)
    ..aOM<FavouriteMediaConnection>(2, _omitFieldNames ? '' : 'manga',
        subBuilder: FavouriteMediaConnection.$_createMessage)
    ..aOM<FavouriteCharacterConnection>(3, _omitFieldNames ? '' : 'characters',
        subBuilder: FavouriteCharacterConnection.$_createMessage)
    ..aOM<FavouriteStaffConnection>(4, _omitFieldNames ? '' : 'staff',
        subBuilder: FavouriteStaffConnection.$_createMessage)
    ..aOM<FavouriteStudioConnection>(5, _omitFieldNames ? '' : 'studios',
        subBuilder: FavouriteStudioConnection.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserFavourites clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserFavourites copyWith(void Function(UserFavourites) updates) =>
      super.copyWith((message) => updates(message as UserFavourites))
          as UserFavourites;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserFavourites() / UserFavourites.new instead')
  static UserFavourites create() => UserFavourites._();
  static $pb.GeneratedMessage $_createMessage() => UserFavourites._();
  @$core.override
  UserFavourites createEmptyInstance() => UserFavourites._();
  @$core.pragma('dart2js:noInline')
  static UserFavourites getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserFavourites>(
          UserFavourites.$_createMessage);
  static UserFavourites? _defaultInstance;

  @$pb.TagNumber(1)
  FavouriteMediaConnection get anime => $_getN(0);
  @$pb.TagNumber(1)
  set anime(FavouriteMediaConnection value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAnime() => $_has(0);
  @$pb.TagNumber(1)
  void clearAnime() => $_clearField(1);
  @$pb.TagNumber(1)
  FavouriteMediaConnection ensureAnime() => $_ensure(0);

  @$pb.TagNumber(2)
  FavouriteMediaConnection get manga => $_getN(1);
  @$pb.TagNumber(2)
  set manga(FavouriteMediaConnection value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasManga() => $_has(1);
  @$pb.TagNumber(2)
  void clearManga() => $_clearField(2);
  @$pb.TagNumber(2)
  FavouriteMediaConnection ensureManga() => $_ensure(1);

  @$pb.TagNumber(3)
  FavouriteCharacterConnection get characters => $_getN(2);
  @$pb.TagNumber(3)
  set characters(FavouriteCharacterConnection value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCharacters() => $_has(2);
  @$pb.TagNumber(3)
  void clearCharacters() => $_clearField(3);
  @$pb.TagNumber(3)
  FavouriteCharacterConnection ensureCharacters() => $_ensure(2);

  @$pb.TagNumber(4)
  FavouriteStaffConnection get staff => $_getN(3);
  @$pb.TagNumber(4)
  set staff(FavouriteStaffConnection value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasStaff() => $_has(3);
  @$pb.TagNumber(4)
  void clearStaff() => $_clearField(4);
  @$pb.TagNumber(4)
  FavouriteStaffConnection ensureStaff() => $_ensure(3);

  @$pb.TagNumber(5)
  FavouriteStudioConnection get studios => $_getN(4);
  @$pb.TagNumber(5)
  set studios(FavouriteStudioConnection value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasStudios() => $_has(4);
  @$pb.TagNumber(5)
  void clearStudios() => $_clearField(5);
  @$pb.TagNumber(5)
  FavouriteStudioConnection ensureStudios() => $_ensure(4);
}

class SocialUser extends $pb.GeneratedMessage {
  factory SocialUser({
    $core.int? id,
    $core.String? name,
    UserAvatar? avatar,
    $core.bool? isFollowing,
    $core.bool? isFollower,
  }) {
    final result = SocialUser._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (avatar != null) result.avatar = avatar;
    if (isFollowing != null) result.isFollowing = isFollowing;
    if (isFollower != null) result.isFollower = isFollower;
    return result;
  }

  SocialUser._();

  factory SocialUser.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocialUser()..mergeFromBuffer(data, registry);
  factory SocialUser.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocialUser()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocialUser',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SocialUser.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOM<UserAvatar>(3, _omitFieldNames ? '' : 'avatar',
        subBuilder: UserAvatar.$_createMessage)
    ..aOB(4, _omitFieldNames ? '' : 'isFollowing')
    ..aOB(5, _omitFieldNames ? '' : 'isFollower')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocialUser clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocialUser copyWith(void Function(SocialUser) updates) =>
      super.copyWith((message) => updates(message as SocialUser)) as SocialUser;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SocialUser() / SocialUser.new instead')
  static SocialUser create() => SocialUser._();
  static $pb.GeneratedMessage $_createMessage() => SocialUser._();
  @$core.override
  SocialUser createEmptyInstance() => SocialUser._();
  @$core.pragma('dart2js:noInline')
  static SocialUser getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocialUser>(SocialUser.$_createMessage);
  static SocialUser? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  UserAvatar get avatar => $_getN(2);
  @$pb.TagNumber(3)
  set avatar(UserAvatar value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasAvatar() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvatar() => $_clearField(3);
  @$pb.TagNumber(3)
  UserAvatar ensureAvatar() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.bool get isFollowing => $_getBF(3);
  @$pb.TagNumber(4)
  set isFollowing($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsFollowing() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsFollowing() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isFollower => $_getBF(4);
  @$pb.TagNumber(5)
  set isFollower($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsFollower() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsFollower() => $_clearField(5);
}

class UserScoreStat extends $pb.GeneratedMessage {
  factory UserScoreStat({
    $core.int? score,
    $core.int? count,
    $core.double? meanScore,
    $core.int? minutesWatched,
    $core.int? chaptersRead,
    $core.Iterable<$core.int>? mediaIds,
  }) {
    final result = UserScoreStat._();
    if (score != null) result.score = score;
    if (count != null) result.count = count;
    if (meanScore != null) result.meanScore = meanScore;
    if (minutesWatched != null) result.minutesWatched = minutesWatched;
    if (chaptersRead != null) result.chaptersRead = chaptersRead;
    if (mediaIds != null) result.mediaIds.addAll(mediaIds);
    return result;
  }

  UserScoreStat._();

  factory UserScoreStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserScoreStat()..mergeFromBuffer(data, registry);
  factory UserScoreStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserScoreStat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserScoreStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserScoreStat.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'score')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aD(3, _omitFieldNames ? '' : 'meanScore')
    ..aI(4, _omitFieldNames ? '' : 'minutesWatched')
    ..aI(5, _omitFieldNames ? '' : 'chaptersRead')
    ..p<$core.int>(6, _omitFieldNames ? '' : 'mediaIds', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserScoreStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserScoreStat copyWith(void Function(UserScoreStat) updates) =>
      super.copyWith((message) => updates(message as UserScoreStat))
          as UserScoreStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserScoreStat() / UserScoreStat.new instead')
  static UserScoreStat create() => UserScoreStat._();
  static $pb.GeneratedMessage $_createMessage() => UserScoreStat._();
  @$core.override
  UserScoreStat createEmptyInstance() => UserScoreStat._();
  @$core.pragma('dart2js:noInline')
  static UserScoreStat getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserScoreStat>(
          UserScoreStat.$_createMessage);
  static UserScoreStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get score => $_getIZ(0);
  @$pb.TagNumber(1)
  set score($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScore() => $_has(0);
  @$pb.TagNumber(1)
  void clearScore() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get meanScore => $_getN(2);
  @$pb.TagNumber(3)
  set meanScore($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMeanScore() => $_has(2);
  @$pb.TagNumber(3)
  void clearMeanScore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minutesWatched => $_getIZ(3);
  @$pb.TagNumber(4)
  set minutesWatched($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinutesWatched() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinutesWatched() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get chaptersRead => $_getIZ(4);
  @$pb.TagNumber(5)
  set chaptersRead($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChaptersRead() => $_has(4);
  @$pb.TagNumber(5)
  void clearChaptersRead() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get mediaIds => $_getList(5);
}

class UserLengthStat extends $pb.GeneratedMessage {
  factory UserLengthStat({
    $core.String? length,
    $core.int? count,
    $core.double? meanScore,
    $core.int? minutesWatched,
    $core.int? chaptersRead,
    $core.Iterable<$core.int>? mediaIds,
  }) {
    final result = UserLengthStat._();
    if (length != null) result.length = length;
    if (count != null) result.count = count;
    if (meanScore != null) result.meanScore = meanScore;
    if (minutesWatched != null) result.minutesWatched = minutesWatched;
    if (chaptersRead != null) result.chaptersRead = chaptersRead;
    if (mediaIds != null) result.mediaIds.addAll(mediaIds);
    return result;
  }

  UserLengthStat._();

  factory UserLengthStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserLengthStat()..mergeFromBuffer(data, registry);
  factory UserLengthStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserLengthStat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserLengthStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserLengthStat.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'length')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aD(3, _omitFieldNames ? '' : 'meanScore')
    ..aI(4, _omitFieldNames ? '' : 'minutesWatched')
    ..aI(5, _omitFieldNames ? '' : 'chaptersRead')
    ..p<$core.int>(6, _omitFieldNames ? '' : 'mediaIds', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserLengthStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserLengthStat copyWith(void Function(UserLengthStat) updates) =>
      super.copyWith((message) => updates(message as UserLengthStat))
          as UserLengthStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserLengthStat() / UserLengthStat.new instead')
  static UserLengthStat create() => UserLengthStat._();
  static $pb.GeneratedMessage $_createMessage() => UserLengthStat._();
  @$core.override
  UserLengthStat createEmptyInstance() => UserLengthStat._();
  @$core.pragma('dart2js:noInline')
  static UserLengthStat getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserLengthStat>(
          UserLengthStat.$_createMessage);
  static UserLengthStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get length => $_getSZ(0);
  @$pb.TagNumber(1)
  set length($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLength() => $_has(0);
  @$pb.TagNumber(1)
  void clearLength() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get meanScore => $_getN(2);
  @$pb.TagNumber(3)
  set meanScore($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMeanScore() => $_has(2);
  @$pb.TagNumber(3)
  void clearMeanScore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minutesWatched => $_getIZ(3);
  @$pb.TagNumber(4)
  set minutesWatched($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinutesWatched() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinutesWatched() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get chaptersRead => $_getIZ(4);
  @$pb.TagNumber(5)
  set chaptersRead($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChaptersRead() => $_has(4);
  @$pb.TagNumber(5)
  void clearChaptersRead() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get mediaIds => $_getList(5);
}

class UserStatusStat extends $pb.GeneratedMessage {
  factory UserStatusStat({
    $core.String? status,
    $core.int? count,
    $core.double? meanScore,
    $core.int? minutesWatched,
    $core.int? chaptersRead,
    $core.Iterable<$core.int>? mediaIds,
  }) {
    final result = UserStatusStat._();
    if (status != null) result.status = status;
    if (count != null) result.count = count;
    if (meanScore != null) result.meanScore = meanScore;
    if (minutesWatched != null) result.minutesWatched = minutesWatched;
    if (chaptersRead != null) result.chaptersRead = chaptersRead;
    if (mediaIds != null) result.mediaIds.addAll(mediaIds);
    return result;
  }

  UserStatusStat._();

  factory UserStatusStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserStatusStat()..mergeFromBuffer(data, registry);
  factory UserStatusStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserStatusStat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserStatusStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserStatusStat.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aD(3, _omitFieldNames ? '' : 'meanScore')
    ..aI(4, _omitFieldNames ? '' : 'minutesWatched')
    ..aI(5, _omitFieldNames ? '' : 'chaptersRead')
    ..p<$core.int>(6, _omitFieldNames ? '' : 'mediaIds', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserStatusStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserStatusStat copyWith(void Function(UserStatusStat) updates) =>
      super.copyWith((message) => updates(message as UserStatusStat))
          as UserStatusStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserStatusStat() / UserStatusStat.new instead')
  static UserStatusStat create() => UserStatusStat._();
  static $pb.GeneratedMessage $_createMessage() => UserStatusStat._();
  @$core.override
  UserStatusStat createEmptyInstance() => UserStatusStat._();
  @$core.pragma('dart2js:noInline')
  static UserStatusStat getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserStatusStat>(
          UserStatusStat.$_createMessage);
  static UserStatusStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get meanScore => $_getN(2);
  @$pb.TagNumber(3)
  set meanScore($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMeanScore() => $_has(2);
  @$pb.TagNumber(3)
  void clearMeanScore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minutesWatched => $_getIZ(3);
  @$pb.TagNumber(4)
  set minutesWatched($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinutesWatched() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinutesWatched() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get chaptersRead => $_getIZ(4);
  @$pb.TagNumber(5)
  set chaptersRead($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChaptersRead() => $_has(4);
  @$pb.TagNumber(5)
  void clearChaptersRead() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get mediaIds => $_getList(5);
}

class UserFormatStat extends $pb.GeneratedMessage {
  factory UserFormatStat({
    $core.String? format,
    $core.int? count,
    $core.double? meanScore,
    $core.int? minutesWatched,
    $core.int? chaptersRead,
    $core.Iterable<$core.int>? mediaIds,
  }) {
    final result = UserFormatStat._();
    if (format != null) result.format = format;
    if (count != null) result.count = count;
    if (meanScore != null) result.meanScore = meanScore;
    if (minutesWatched != null) result.minutesWatched = minutesWatched;
    if (chaptersRead != null) result.chaptersRead = chaptersRead;
    if (mediaIds != null) result.mediaIds.addAll(mediaIds);
    return result;
  }

  UserFormatStat._();

  factory UserFormatStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserFormatStat()..mergeFromBuffer(data, registry);
  factory UserFormatStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserFormatStat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserFormatStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserFormatStat.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'format')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aD(3, _omitFieldNames ? '' : 'meanScore')
    ..aI(4, _omitFieldNames ? '' : 'minutesWatched')
    ..aI(5, _omitFieldNames ? '' : 'chaptersRead')
    ..p<$core.int>(6, _omitFieldNames ? '' : 'mediaIds', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserFormatStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserFormatStat copyWith(void Function(UserFormatStat) updates) =>
      super.copyWith((message) => updates(message as UserFormatStat))
          as UserFormatStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserFormatStat() / UserFormatStat.new instead')
  static UserFormatStat create() => UserFormatStat._();
  static $pb.GeneratedMessage $_createMessage() => UserFormatStat._();
  @$core.override
  UserFormatStat createEmptyInstance() => UserFormatStat._();
  @$core.pragma('dart2js:noInline')
  static UserFormatStat getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserFormatStat>(
          UserFormatStat.$_createMessage);
  static UserFormatStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get format => $_getSZ(0);
  @$pb.TagNumber(1)
  set format($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFormat() => $_has(0);
  @$pb.TagNumber(1)
  void clearFormat() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get meanScore => $_getN(2);
  @$pb.TagNumber(3)
  set meanScore($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMeanScore() => $_has(2);
  @$pb.TagNumber(3)
  void clearMeanScore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minutesWatched => $_getIZ(3);
  @$pb.TagNumber(4)
  set minutesWatched($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinutesWatched() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinutesWatched() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get chaptersRead => $_getIZ(4);
  @$pb.TagNumber(5)
  set chaptersRead($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChaptersRead() => $_has(4);
  @$pb.TagNumber(5)
  void clearChaptersRead() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get mediaIds => $_getList(5);
}

class UserReleaseYearStat extends $pb.GeneratedMessage {
  factory UserReleaseYearStat({
    $core.int? releaseYear,
    $core.int? count,
    $core.double? meanScore,
    $core.int? minutesWatched,
    $core.int? chaptersRead,
    $core.Iterable<$core.int>? mediaIds,
  }) {
    final result = UserReleaseYearStat._();
    if (releaseYear != null) result.releaseYear = releaseYear;
    if (count != null) result.count = count;
    if (meanScore != null) result.meanScore = meanScore;
    if (minutesWatched != null) result.minutesWatched = minutesWatched;
    if (chaptersRead != null) result.chaptersRead = chaptersRead;
    if (mediaIds != null) result.mediaIds.addAll(mediaIds);
    return result;
  }

  UserReleaseYearStat._();

  factory UserReleaseYearStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserReleaseYearStat()..mergeFromBuffer(data, registry);
  factory UserReleaseYearStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserReleaseYearStat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserReleaseYearStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserReleaseYearStat.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'releaseYear')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aD(3, _omitFieldNames ? '' : 'meanScore')
    ..aI(4, _omitFieldNames ? '' : 'minutesWatched')
    ..aI(5, _omitFieldNames ? '' : 'chaptersRead')
    ..p<$core.int>(6, _omitFieldNames ? '' : 'mediaIds', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserReleaseYearStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserReleaseYearStat copyWith(void Function(UserReleaseYearStat) updates) =>
      super.copyWith((message) => updates(message as UserReleaseYearStat))
          as UserReleaseYearStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use UserReleaseYearStat() / UserReleaseYearStat.new instead')
  static UserReleaseYearStat create() => UserReleaseYearStat._();
  static $pb.GeneratedMessage $_createMessage() => UserReleaseYearStat._();
  @$core.override
  UserReleaseYearStat createEmptyInstance() => UserReleaseYearStat._();
  @$core.pragma('dart2js:noInline')
  static UserReleaseYearStat getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UserReleaseYearStat>(
          UserReleaseYearStat.$_createMessage);
  static UserReleaseYearStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get releaseYear => $_getIZ(0);
  @$pb.TagNumber(1)
  set releaseYear($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReleaseYear() => $_has(0);
  @$pb.TagNumber(1)
  void clearReleaseYear() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get meanScore => $_getN(2);
  @$pb.TagNumber(3)
  set meanScore($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMeanScore() => $_has(2);
  @$pb.TagNumber(3)
  void clearMeanScore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minutesWatched => $_getIZ(3);
  @$pb.TagNumber(4)
  set minutesWatched($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinutesWatched() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinutesWatched() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get chaptersRead => $_getIZ(4);
  @$pb.TagNumber(5)
  set chaptersRead($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChaptersRead() => $_has(4);
  @$pb.TagNumber(5)
  void clearChaptersRead() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get mediaIds => $_getList(5);
}

class UserMediaStatistics extends $pb.GeneratedMessage {
  factory UserMediaStatistics({
    $core.int? count,
    $core.double? meanScore,
    $core.double? standardDeviation,
    $core.int? minutesWatched,
    $core.int? episodesWatched,
    $core.int? chaptersRead,
    $core.int? volumesRead,
    $core.Iterable<UserScoreStat>? scores,
    $core.Iterable<UserLengthStat>? lengths,
    $core.Iterable<UserStatusStat>? statuses,
    $core.Iterable<UserFormatStat>? formats,
    $core.Iterable<UserReleaseYearStat>? releaseYears,
  }) {
    final result = UserMediaStatistics._();
    if (count != null) result.count = count;
    if (meanScore != null) result.meanScore = meanScore;
    if (standardDeviation != null) result.standardDeviation = standardDeviation;
    if (minutesWatched != null) result.minutesWatched = minutesWatched;
    if (episodesWatched != null) result.episodesWatched = episodesWatched;
    if (chaptersRead != null) result.chaptersRead = chaptersRead;
    if (volumesRead != null) result.volumesRead = volumesRead;
    if (scores != null) result.scores.addAll(scores);
    if (lengths != null) result.lengths.addAll(lengths);
    if (statuses != null) result.statuses.addAll(statuses);
    if (formats != null) result.formats.addAll(formats);
    if (releaseYears != null) result.releaseYears.addAll(releaseYears);
    return result;
  }

  UserMediaStatistics._();

  factory UserMediaStatistics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserMediaStatistics()..mergeFromBuffer(data, registry);
  factory UserMediaStatistics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserMediaStatistics()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserMediaStatistics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserMediaStatistics.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..aD(2, _omitFieldNames ? '' : 'meanScore')
    ..aD(3, _omitFieldNames ? '' : 'standardDeviation')
    ..aI(4, _omitFieldNames ? '' : 'minutesWatched')
    ..aI(5, _omitFieldNames ? '' : 'episodesWatched')
    ..aI(6, _omitFieldNames ? '' : 'chaptersRead')
    ..aI(7, _omitFieldNames ? '' : 'volumesRead')
    ..pPM<UserScoreStat>(8, _omitFieldNames ? '' : 'scores',
        subBuilder: UserScoreStat.$_createMessage)
    ..pPM<UserLengthStat>(9, _omitFieldNames ? '' : 'lengths',
        subBuilder: UserLengthStat.$_createMessage)
    ..pPM<UserStatusStat>(10, _omitFieldNames ? '' : 'statuses',
        subBuilder: UserStatusStat.$_createMessage)
    ..pPM<UserFormatStat>(11, _omitFieldNames ? '' : 'formats',
        subBuilder: UserFormatStat.$_createMessage)
    ..pPM<UserReleaseYearStat>(12, _omitFieldNames ? '' : 'releaseYears',
        subBuilder: UserReleaseYearStat.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserMediaStatistics clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserMediaStatistics copyWith(void Function(UserMediaStatistics) updates) =>
      super.copyWith((message) => updates(message as UserMediaStatistics))
          as UserMediaStatistics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use UserMediaStatistics() / UserMediaStatistics.new instead')
  static UserMediaStatistics create() => UserMediaStatistics._();
  static $pb.GeneratedMessage $_createMessage() => UserMediaStatistics._();
  @$core.override
  UserMediaStatistics createEmptyInstance() => UserMediaStatistics._();
  @$core.pragma('dart2js:noInline')
  static UserMediaStatistics getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UserMediaStatistics>(
          UserMediaStatistics.$_createMessage);
  static UserMediaStatistics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get meanScore => $_getN(1);
  @$pb.TagNumber(2)
  set meanScore($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMeanScore() => $_has(1);
  @$pb.TagNumber(2)
  void clearMeanScore() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get standardDeviation => $_getN(2);
  @$pb.TagNumber(3)
  set standardDeviation($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStandardDeviation() => $_has(2);
  @$pb.TagNumber(3)
  void clearStandardDeviation() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minutesWatched => $_getIZ(3);
  @$pb.TagNumber(4)
  set minutesWatched($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinutesWatched() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinutesWatched() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get episodesWatched => $_getIZ(4);
  @$pb.TagNumber(5)
  set episodesWatched($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEpisodesWatched() => $_has(4);
  @$pb.TagNumber(5)
  void clearEpisodesWatched() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get chaptersRead => $_getIZ(5);
  @$pb.TagNumber(6)
  set chaptersRead($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasChaptersRead() => $_has(5);
  @$pb.TagNumber(6)
  void clearChaptersRead() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get volumesRead => $_getIZ(6);
  @$pb.TagNumber(7)
  set volumesRead($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasVolumesRead() => $_has(6);
  @$pb.TagNumber(7)
  void clearVolumesRead() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<UserScoreStat> get scores => $_getList(7);

  @$pb.TagNumber(9)
  $pb.PbList<UserLengthStat> get lengths => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<UserStatusStat> get statuses => $_getList(9);

  @$pb.TagNumber(11)
  $pb.PbList<UserFormatStat> get formats => $_getList(10);

  @$pb.TagNumber(12)
  $pb.PbList<UserReleaseYearStat> get releaseYears => $_getList(11);
}

class UserStatistics extends $pb.GeneratedMessage {
  factory UserStatistics({
    UserMediaStatistics? anime,
    UserMediaStatistics? manga,
  }) {
    final result = UserStatistics._();
    if (anime != null) result.anime = anime;
    if (manga != null) result.manga = manga;
    return result;
  }

  UserStatistics._();

  factory UserStatistics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserStatistics()..mergeFromBuffer(data, registry);
  factory UserStatistics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserStatistics()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserStatistics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UserStatistics.$_createMessage)
    ..aOM<UserMediaStatistics>(1, _omitFieldNames ? '' : 'anime',
        subBuilder: UserMediaStatistics.$_createMessage)
    ..aOM<UserMediaStatistics>(2, _omitFieldNames ? '' : 'manga',
        subBuilder: UserMediaStatistics.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserStatistics clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserStatistics copyWith(void Function(UserStatistics) updates) =>
      super.copyWith((message) => updates(message as UserStatistics))
          as UserStatistics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserStatistics() / UserStatistics.new instead')
  static UserStatistics create() => UserStatistics._();
  static $pb.GeneratedMessage $_createMessage() => UserStatistics._();
  @$core.override
  UserStatistics createEmptyInstance() => UserStatistics._();
  @$core.pragma('dart2js:noInline')
  static UserStatistics getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserStatistics>(
          UserStatistics.$_createMessage);
  static UserStatistics? _defaultInstance;

  @$pb.TagNumber(1)
  UserMediaStatistics get anime => $_getN(0);
  @$pb.TagNumber(1)
  set anime(UserMediaStatistics value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAnime() => $_has(0);
  @$pb.TagNumber(1)
  void clearAnime() => $_clearField(1);
  @$pb.TagNumber(1)
  UserMediaStatistics ensureAnime() => $_ensure(0);

  @$pb.TagNumber(2)
  UserMediaStatistics get manga => $_getN(1);
  @$pb.TagNumber(2)
  set manga(UserMediaStatistics value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasManga() => $_has(1);
  @$pb.TagNumber(2)
  void clearManga() => $_clearField(2);
  @$pb.TagNumber(2)
  UserMediaStatistics ensureManga() => $_ensure(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
