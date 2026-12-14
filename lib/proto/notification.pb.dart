// This is a generated file - do not edit.
//
// Generated from notification.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'media_character.pb.dart' as $3;
import 'media_min.pb.dart' as $1;
import 'media_staff.pb.dart' as $2;
import 'user.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class NotificationThread extends $pb.GeneratedMessage {
  factory NotificationThread({
    $core.int? id,
    $core.String? title,
    $core.String? siteUrl,
  }) {
    final result = NotificationThread._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (siteUrl != null) result.siteUrl = siteUrl;
    return result;
  }

  NotificationThread._();

  factory NotificationThread.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationThread()..mergeFromBuffer(data, registry);
  factory NotificationThread.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationThread()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotificationThread',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: NotificationThread.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'siteUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationThread clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationThread copyWith(void Function(NotificationThread) updates) =>
      super.copyWith((message) => updates(message as NotificationThread))
          as NotificationThread;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NotificationThread() / NotificationThread.new instead')
  static NotificationThread create() => NotificationThread._();
  static $pb.GeneratedMessage $_createMessage() => NotificationThread._();
  @$core.override
  NotificationThread createEmptyInstance() => NotificationThread._();
  @$core.pragma('dart2js:noInline')
  static NotificationThread getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NotificationThread>(
          NotificationThread.$_createMessage);
  static NotificationThread? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get siteUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set siteUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSiteUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearSiteUrl() => $_clearField(3);
}

class NotificationItem extends $pb.GeneratedMessage {
  factory NotificationItem({
    $core.int? id,
    $core.String? type,
    $core.int? createdAt,
    $core.String? context,
    $core.Iterable<$core.String>? contexts,
    $core.String? reason,
    $core.String? status,
    $core.String? notes,
    $core.int? episode,
    $core.bool? pending,
    $core.int? userId,
    $core.int? activityId,
    $core.int? commentId,
    $core.int? threadId,
    $core.int? mediaId,
    $core.int? animeId,
    $core.String? submittedTitle,
    $core.String? deletedMediaTitle,
    $core.Iterable<$core.String>? deletedMediaTitles,
    $0.UserActivityUser? user,
    $1.MediaMin? media,
    $2.StaffMin? staff,
    $3.CharacterMin? character,
    NotificationThread? thread,
    $core.String? commentSiteUrl,
  }) {
    final result = NotificationItem._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (createdAt != null) result.createdAt = createdAt;
    if (context != null) result.context = context;
    if (contexts != null) result.contexts.addAll(contexts);
    if (reason != null) result.reason = reason;
    if (status != null) result.status = status;
    if (notes != null) result.notes = notes;
    if (episode != null) result.episode = episode;
    if (pending != null) result.pending = pending;
    if (userId != null) result.userId = userId;
    if (activityId != null) result.activityId = activityId;
    if (commentId != null) result.commentId = commentId;
    if (threadId != null) result.threadId = threadId;
    if (mediaId != null) result.mediaId = mediaId;
    if (animeId != null) result.animeId = animeId;
    if (submittedTitle != null) result.submittedTitle = submittedTitle;
    if (deletedMediaTitle != null) result.deletedMediaTitle = deletedMediaTitle;
    if (deletedMediaTitles != null)
      result.deletedMediaTitles.addAll(deletedMediaTitles);
    if (user != null) result.user = user;
    if (media != null) result.media = media;
    if (staff != null) result.staff = staff;
    if (character != null) result.character = character;
    if (thread != null) result.thread = thread;
    if (commentSiteUrl != null) result.commentSiteUrl = commentSiteUrl;
    return result;
  }

  NotificationItem._();

  factory NotificationItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationItem()..mergeFromBuffer(data, registry);
  factory NotificationItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotificationItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: NotificationItem.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aI(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'context')
    ..pPS(5, _omitFieldNames ? '' : 'contexts')
    ..aOS(6, _omitFieldNames ? '' : 'reason')
    ..aOS(7, _omitFieldNames ? '' : 'status')
    ..aOS(8, _omitFieldNames ? '' : 'notes')
    ..aI(9, _omitFieldNames ? '' : 'episode')
    ..aOB(10, _omitFieldNames ? '' : 'pending')
    ..aI(11, _omitFieldNames ? '' : 'userId')
    ..aI(12, _omitFieldNames ? '' : 'activityId')
    ..aI(13, _omitFieldNames ? '' : 'commentId')
    ..aI(14, _omitFieldNames ? '' : 'threadId')
    ..aI(15, _omitFieldNames ? '' : 'mediaId')
    ..aI(16, _omitFieldNames ? '' : 'animeId')
    ..aOS(17, _omitFieldNames ? '' : 'submittedTitle')
    ..aOS(18, _omitFieldNames ? '' : 'deletedMediaTitle')
    ..pPS(19, _omitFieldNames ? '' : 'deletedMediaTitles')
    ..aOM<$0.UserActivityUser>(20, _omitFieldNames ? '' : 'user',
        subBuilder: $0.UserActivityUser.$_createMessage)
    ..aOM<$1.MediaMin>(21, _omitFieldNames ? '' : 'media',
        subBuilder: $1.MediaMin.$_createMessage)
    ..aOM<$2.StaffMin>(22, _omitFieldNames ? '' : 'staff',
        subBuilder: $2.StaffMin.$_createMessage)
    ..aOM<$3.CharacterMin>(23, _omitFieldNames ? '' : 'character',
        subBuilder: $3.CharacterMin.$_createMessage)
    ..aOM<NotificationThread>(24, _omitFieldNames ? '' : 'thread',
        subBuilder: NotificationThread.$_createMessage)
    ..aOS(25, _omitFieldNames ? '' : 'commentSiteUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationItem copyWith(void Function(NotificationItem) updates) =>
      super.copyWith((message) => updates(message as NotificationItem))
          as NotificationItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NotificationItem() / NotificationItem.new instead')
  static NotificationItem create() => NotificationItem._();
  static $pb.GeneratedMessage $_createMessage() => NotificationItem._();
  @$core.override
  NotificationItem createEmptyInstance() => NotificationItem._();
  @$core.pragma('dart2js:noInline')
  static NotificationItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NotificationItem>(
          NotificationItem.$_createMessage);
  static NotificationItem? _defaultInstance;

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
  $core.String get context => $_getSZ(3);
  @$pb.TagNumber(4)
  set context($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContext() => $_has(3);
  @$pb.TagNumber(4)
  void clearContext() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get contexts => $_getList(4);

  @$pb.TagNumber(6)
  $core.String get reason => $_getSZ(5);
  @$pb.TagNumber(6)
  set reason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearReason() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get status => $_getSZ(6);
  @$pb.TagNumber(7)
  set status($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatus() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get notes => $_getSZ(7);
  @$pb.TagNumber(8)
  set notes($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasNotes() => $_has(7);
  @$pb.TagNumber(8)
  void clearNotes() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get episode => $_getIZ(8);
  @$pb.TagNumber(9)
  set episode($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasEpisode() => $_has(8);
  @$pb.TagNumber(9)
  void clearEpisode() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get pending => $_getBF(9);
  @$pb.TagNumber(10)
  set pending($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPending() => $_has(9);
  @$pb.TagNumber(10)
  void clearPending() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get userId => $_getIZ(10);
  @$pb.TagNumber(11)
  set userId($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasUserId() => $_has(10);
  @$pb.TagNumber(11)
  void clearUserId() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get activityId => $_getIZ(11);
  @$pb.TagNumber(12)
  set activityId($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasActivityId() => $_has(11);
  @$pb.TagNumber(12)
  void clearActivityId() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get commentId => $_getIZ(12);
  @$pb.TagNumber(13)
  set commentId($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasCommentId() => $_has(12);
  @$pb.TagNumber(13)
  void clearCommentId() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get threadId => $_getIZ(13);
  @$pb.TagNumber(14)
  set threadId($core.int value) => $_setSignedInt32(13, value);
  @$pb.TagNumber(14)
  $core.bool hasThreadId() => $_has(13);
  @$pb.TagNumber(14)
  void clearThreadId() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get mediaId => $_getIZ(14);
  @$pb.TagNumber(15)
  set mediaId($core.int value) => $_setSignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasMediaId() => $_has(14);
  @$pb.TagNumber(15)
  void clearMediaId() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get animeId => $_getIZ(15);
  @$pb.TagNumber(16)
  set animeId($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasAnimeId() => $_has(15);
  @$pb.TagNumber(16)
  void clearAnimeId() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get submittedTitle => $_getSZ(16);
  @$pb.TagNumber(17)
  set submittedTitle($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasSubmittedTitle() => $_has(16);
  @$pb.TagNumber(17)
  void clearSubmittedTitle() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get deletedMediaTitle => $_getSZ(17);
  @$pb.TagNumber(18)
  set deletedMediaTitle($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasDeletedMediaTitle() => $_has(17);
  @$pb.TagNumber(18)
  void clearDeletedMediaTitle() => $_clearField(18);

  @$pb.TagNumber(19)
  $pb.PbList<$core.String> get deletedMediaTitles => $_getList(18);

  @$pb.TagNumber(20)
  $0.UserActivityUser get user => $_getN(19);
  @$pb.TagNumber(20)
  set user($0.UserActivityUser value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasUser() => $_has(19);
  @$pb.TagNumber(20)
  void clearUser() => $_clearField(20);
  @$pb.TagNumber(20)
  $0.UserActivityUser ensureUser() => $_ensure(19);

  @$pb.TagNumber(21)
  $1.MediaMin get media => $_getN(20);
  @$pb.TagNumber(21)
  set media($1.MediaMin value) => $_setField(21, value);
  @$pb.TagNumber(21)
  $core.bool hasMedia() => $_has(20);
  @$pb.TagNumber(21)
  void clearMedia() => $_clearField(21);
  @$pb.TagNumber(21)
  $1.MediaMin ensureMedia() => $_ensure(20);

  @$pb.TagNumber(22)
  $2.StaffMin get staff => $_getN(21);
  @$pb.TagNumber(22)
  set staff($2.StaffMin value) => $_setField(22, value);
  @$pb.TagNumber(22)
  $core.bool hasStaff() => $_has(21);
  @$pb.TagNumber(22)
  void clearStaff() => $_clearField(22);
  @$pb.TagNumber(22)
  $2.StaffMin ensureStaff() => $_ensure(21);

  @$pb.TagNumber(23)
  $3.CharacterMin get character => $_getN(22);
  @$pb.TagNumber(23)
  set character($3.CharacterMin value) => $_setField(23, value);
  @$pb.TagNumber(23)
  $core.bool hasCharacter() => $_has(22);
  @$pb.TagNumber(23)
  void clearCharacter() => $_clearField(23);
  @$pb.TagNumber(23)
  $3.CharacterMin ensureCharacter() => $_ensure(22);

  @$pb.TagNumber(24)
  NotificationThread get thread => $_getN(23);
  @$pb.TagNumber(24)
  set thread(NotificationThread value) => $_setField(24, value);
  @$pb.TagNumber(24)
  $core.bool hasThread() => $_has(23);
  @$pb.TagNumber(24)
  void clearThread() => $_clearField(24);
  @$pb.TagNumber(24)
  NotificationThread ensureThread() => $_ensure(23);

  @$pb.TagNumber(25)
  $core.String get commentSiteUrl => $_getSZ(24);
  @$pb.TagNumber(25)
  set commentSiteUrl($core.String value) => $_setString(24, value);
  @$pb.TagNumber(25)
  $core.bool hasCommentSiteUrl() => $_has(24);
  @$pb.TagNumber(25)
  void clearCommentSiteUrl() => $_clearField(25);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
