// This is a generated file - do not edit.
//
// Generated from viewer.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ViewerAvatar extends $pb.GeneratedMessage {
  factory ViewerAvatar({
    $core.String? medium,
  }) {
    final result = ViewerAvatar._();
    if (medium != null) result.medium = medium;
    return result;
  }

  ViewerAvatar._();

  factory ViewerAvatar.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ViewerAvatar()..mergeFromBuffer(data, registry);
  factory ViewerAvatar.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ViewerAvatar()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ViewerAvatar',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ViewerAvatar.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'medium')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ViewerAvatar clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ViewerAvatar copyWith(void Function(ViewerAvatar) updates) =>
      super.copyWith((message) => updates(message as ViewerAvatar))
          as ViewerAvatar;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ViewerAvatar() / ViewerAvatar.new instead')
  static ViewerAvatar create() => ViewerAvatar._();
  static $pb.GeneratedMessage $_createMessage() => ViewerAvatar._();
  @$core.override
  ViewerAvatar createEmptyInstance() => ViewerAvatar._();
  @$core.pragma('dart2js:noInline')
  static ViewerAvatar getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ViewerAvatar>(
          ViewerAvatar.$_createMessage);
  static ViewerAvatar? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get medium => $_getSZ(0);
  @$pb.TagNumber(1)
  set medium($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMedium() => $_has(0);
  @$pb.TagNumber(1)
  void clearMedium() => $_clearField(1);
}

class NotificationOption extends $pb.GeneratedMessage {
  factory NotificationOption({
    $core.String? type,
    $core.bool? enabled,
  }) {
    final result = NotificationOption._();
    if (type != null) result.type = type;
    if (enabled != null) result.enabled = enabled;
    return result;
  }

  NotificationOption._();

  factory NotificationOption.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationOption()..mergeFromBuffer(data, registry);
  factory NotificationOption.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationOption()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotificationOption',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: NotificationOption.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOB(2, _omitFieldNames ? '' : 'enabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationOption clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationOption copyWith(void Function(NotificationOption) updates) =>
      super.copyWith((message) => updates(message as NotificationOption))
          as NotificationOption;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NotificationOption() / NotificationOption.new instead')
  static NotificationOption create() => NotificationOption._();
  static $pb.GeneratedMessage $_createMessage() => NotificationOption._();
  @$core.override
  NotificationOption createEmptyInstance() => NotificationOption._();
  @$core.pragma('dart2js:noInline')
  static NotificationOption getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NotificationOption>(
          NotificationOption.$_createMessage);
  static NotificationOption? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get enabled => $_getBF(1);
  @$pb.TagNumber(2)
  set enabled($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEnabled() => $_has(1);
  @$pb.TagNumber(2)
  void clearEnabled() => $_clearField(2);
}

class Viewer extends $pb.GeneratedMessage {
  factory Viewer({
    $core.int? id,
    $core.String? name,
    $core.int? createdAt,
    ViewerAvatar? avatar,
    $core.Iterable<$core.String>? animeCustomLists,
    $core.Iterable<$core.String>? mangaCustomLists,
    $core.int? unreadNotificationCount,
    $core.String? titleLanguage,
    $core.String? staffNameLanguage,
    $core.bool? displayAdultContent,
    $core.bool? includeAdultContentInSearch,
    $core.bool? displayAdultActivities,
    $core.bool? restrictMessagesToFollowing,
    $core.String? privacy,
    $core.String? timezone,
    $core.int? activityMergeTime,
    $core.bool? airingNotifications,
    $core.Iterable<NotificationOption>? notificationOptions,
  }) {
    final result = Viewer._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (createdAt != null) result.createdAt = createdAt;
    if (avatar != null) result.avatar = avatar;
    if (animeCustomLists != null)
      result.animeCustomLists.addAll(animeCustomLists);
    if (mangaCustomLists != null)
      result.mangaCustomLists.addAll(mangaCustomLists);
    if (unreadNotificationCount != null)
      result.unreadNotificationCount = unreadNotificationCount;
    if (titleLanguage != null) result.titleLanguage = titleLanguage;
    if (staffNameLanguage != null) result.staffNameLanguage = staffNameLanguage;
    if (displayAdultContent != null)
      result.displayAdultContent = displayAdultContent;
    if (includeAdultContentInSearch != null)
      result.includeAdultContentInSearch = includeAdultContentInSearch;
    if (displayAdultActivities != null)
      result.displayAdultActivities = displayAdultActivities;
    if (restrictMessagesToFollowing != null)
      result.restrictMessagesToFollowing = restrictMessagesToFollowing;
    if (privacy != null) result.privacy = privacy;
    if (timezone != null) result.timezone = timezone;
    if (activityMergeTime != null) result.activityMergeTime = activityMergeTime;
    if (airingNotifications != null)
      result.airingNotifications = airingNotifications;
    if (notificationOptions != null)
      result.notificationOptions.addAll(notificationOptions);
    return result;
  }

  Viewer._();

  factory Viewer.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Viewer()..mergeFromBuffer(data, registry);
  factory Viewer.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Viewer()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Viewer',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: Viewer.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aI(3, _omitFieldNames ? '' : 'createdAt')
    ..aOM<ViewerAvatar>(4, _omitFieldNames ? '' : 'avatar',
        subBuilder: ViewerAvatar.$_createMessage)
    ..pPS(5, _omitFieldNames ? '' : 'animeCustomLists')
    ..pPS(6, _omitFieldNames ? '' : 'mangaCustomLists')
    ..aI(7, _omitFieldNames ? '' : 'unreadNotificationCount')
    ..aOS(8, _omitFieldNames ? '' : 'titleLanguage')
    ..aOS(9, _omitFieldNames ? '' : 'staffNameLanguage')
    ..aOB(10, _omitFieldNames ? '' : 'displayAdultContent')
    ..aOB(11, _omitFieldNames ? '' : 'includeAdultContentInSearch')
    ..aOB(12, _omitFieldNames ? '' : 'displayAdultActivities')
    ..aOB(13, _omitFieldNames ? '' : 'restrictMessagesToFollowing')
    ..aOS(14, _omitFieldNames ? '' : 'privacy')
    ..aOS(15, _omitFieldNames ? '' : 'timezone')
    ..aI(16, _omitFieldNames ? '' : 'activityMergeTime')
    ..aOB(17, _omitFieldNames ? '' : 'airingNotifications')
    ..pPM<NotificationOption>(18, _omitFieldNames ? '' : 'notificationOptions',
        subBuilder: NotificationOption.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Viewer clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Viewer copyWith(void Function(Viewer) updates) =>
      super.copyWith((message) => updates(message as Viewer)) as Viewer;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Viewer() / Viewer.new instead')
  static Viewer create() => Viewer._();
  static $pb.GeneratedMessage $_createMessage() => Viewer._();
  @$core.override
  Viewer createEmptyInstance() => Viewer._();
  @$core.pragma('dart2js:noInline')
  static Viewer getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Viewer>(Viewer.$_createMessage);
  static Viewer? _defaultInstance;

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
  $core.int get createdAt => $_getIZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  ViewerAvatar get avatar => $_getN(3);
  @$pb.TagNumber(4)
  set avatar(ViewerAvatar value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatar() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatar() => $_clearField(4);
  @$pb.TagNumber(4)
  ViewerAvatar ensureAvatar() => $_ensure(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get animeCustomLists => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get mangaCustomLists => $_getList(5);

  @$pb.TagNumber(7)
  $core.int get unreadNotificationCount => $_getIZ(6);
  @$pb.TagNumber(7)
  set unreadNotificationCount($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUnreadNotificationCount() => $_has(6);
  @$pb.TagNumber(7)
  void clearUnreadNotificationCount() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get titleLanguage => $_getSZ(7);
  @$pb.TagNumber(8)
  set titleLanguage($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTitleLanguage() => $_has(7);
  @$pb.TagNumber(8)
  void clearTitleLanguage() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get staffNameLanguage => $_getSZ(8);
  @$pb.TagNumber(9)
  set staffNameLanguage($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStaffNameLanguage() => $_has(8);
  @$pb.TagNumber(9)
  void clearStaffNameLanguage() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get displayAdultContent => $_getBF(9);
  @$pb.TagNumber(10)
  set displayAdultContent($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDisplayAdultContent() => $_has(9);
  @$pb.TagNumber(10)
  void clearDisplayAdultContent() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get includeAdultContentInSearch => $_getBF(10);
  @$pb.TagNumber(11)
  set includeAdultContentInSearch($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasIncludeAdultContentInSearch() => $_has(10);
  @$pb.TagNumber(11)
  void clearIncludeAdultContentInSearch() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get displayAdultActivities => $_getBF(11);
  @$pb.TagNumber(12)
  set displayAdultActivities($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasDisplayAdultActivities() => $_has(11);
  @$pb.TagNumber(12)
  void clearDisplayAdultActivities() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get restrictMessagesToFollowing => $_getBF(12);
  @$pb.TagNumber(13)
  set restrictMessagesToFollowing($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasRestrictMessagesToFollowing() => $_has(12);
  @$pb.TagNumber(13)
  void clearRestrictMessagesToFollowing() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get privacy => $_getSZ(13);
  @$pb.TagNumber(14)
  set privacy($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasPrivacy() => $_has(13);
  @$pb.TagNumber(14)
  void clearPrivacy() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get timezone => $_getSZ(14);
  @$pb.TagNumber(15)
  set timezone($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasTimezone() => $_has(14);
  @$pb.TagNumber(15)
  void clearTimezone() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get activityMergeTime => $_getIZ(15);
  @$pb.TagNumber(16)
  set activityMergeTime($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasActivityMergeTime() => $_has(15);
  @$pb.TagNumber(16)
  void clearActivityMergeTime() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.bool get airingNotifications => $_getBF(16);
  @$pb.TagNumber(17)
  set airingNotifications($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasAiringNotifications() => $_has(16);
  @$pb.TagNumber(17)
  void clearAiringNotifications() => $_clearField(17);

  @$pb.TagNumber(18)
  $pb.PbList<NotificationOption> get notificationOptions => $_getList(17);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
