// This is a generated file - do not edit.
//
// Generated from api.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'common.pb.dart' as $5;
import 'media.pb.dart' as $3;
import 'media_activity.pb.dart' as $6;
import 'media_character.pb.dart' as $11;
import 'media_list.pb.dart' as $0;
import 'media_list_entry.pb.dart' as $2;
import 'media_min.pb.dart' as $10;
import 'media_misc.pb.dart' as $9;
import 'media_review.pb.dart' as $4;
import 'media_staff.pb.dart' as $8;
import 'media_studio.pb.dart' as $7;
import 'notification.pb.dart' as $13;
import 'user.pb.dart' as $12;
import 'viewer.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class FetchMediaListRequest extends $pb.GeneratedMessage {
  factory FetchMediaListRequest({
    $core.int? userId,
    $core.String? type,
    $core.Iterable<$core.String>? sort,
  }) {
    final result = FetchMediaListRequest._();
    if (userId != null) result.userId = userId;
    if (type != null) result.type = type;
    if (sort != null) result.sort.addAll(sort);
    return result;
  }

  FetchMediaListRequest._();

  factory FetchMediaListRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaListRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaListRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaListRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaListRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaListRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..pPS(3, _omitFieldNames ? '' : 'sort')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaListRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaListRequest copyWith(
          void Function(FetchMediaListRequest) updates) =>
      super.copyWith((message) => updates(message as FetchMediaListRequest))
          as FetchMediaListRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaListRequest() / FetchMediaListRequest.new instead')
  static FetchMediaListRequest create() => FetchMediaListRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaListRequest._();
  @$core.override
  FetchMediaListRequest createEmptyInstance() => FetchMediaListRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaListRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaListRequest>(
          FetchMediaListRequest.$_createMessage);
  static FetchMediaListRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sort => $_getList(2);
}

class FetchMediaListResponse extends $pb.GeneratedMessage {
  factory FetchMediaListResponse({
    $0.MediaListCollection? collection,
    $core.String? error,
  }) {
    final result = FetchMediaListResponse._();
    if (collection != null) result.collection = collection;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaListResponse._();

  factory FetchMediaListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaListResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaListResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaListResponse.$_createMessage)
    ..aOM<$0.MediaListCollection>(1, _omitFieldNames ? '' : 'collection',
        subBuilder: $0.MediaListCollection.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaListResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaListResponse copyWith(
          void Function(FetchMediaListResponse) updates) =>
      super.copyWith((message) => updates(message as FetchMediaListResponse))
          as FetchMediaListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaListResponse() / FetchMediaListResponse.new instead')
  static FetchMediaListResponse create() => FetchMediaListResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaListResponse._();
  @$core.override
  FetchMediaListResponse createEmptyInstance() => FetchMediaListResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaListResponse>(
          FetchMediaListResponse.$_createMessage);
  static FetchMediaListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $0.MediaListCollection get collection => $_getN(0);
  @$pb.TagNumber(1)
  set collection($0.MediaListCollection value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCollection() => $_has(0);
  @$pb.TagNumber(1)
  void clearCollection() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.MediaListCollection ensureCollection() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchViewerResponse extends $pb.GeneratedMessage {
  factory FetchViewerResponse({
    $1.Viewer? viewer,
    $core.String? error,
  }) {
    final result = FetchViewerResponse._();
    if (viewer != null) result.viewer = viewer;
    if (error != null) result.error = error;
    return result;
  }

  FetchViewerResponse._();

  factory FetchViewerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchViewerResponse()..mergeFromBuffer(data, registry);
  factory FetchViewerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchViewerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchViewerResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchViewerResponse.$_createMessage)
    ..aOM<$1.Viewer>(1, _omitFieldNames ? '' : 'viewer',
        subBuilder: $1.Viewer.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchViewerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchViewerResponse copyWith(void Function(FetchViewerResponse) updates) =>
      super.copyWith((message) => updates(message as FetchViewerResponse))
          as FetchViewerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use FetchViewerResponse() / FetchViewerResponse.new instead')
  static FetchViewerResponse create() => FetchViewerResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchViewerResponse._();
  @$core.override
  FetchViewerResponse createEmptyInstance() => FetchViewerResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchViewerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchViewerResponse>(
          FetchViewerResponse.$_createMessage);
  static FetchViewerResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $1.Viewer get viewer => $_getN(0);
  @$pb.TagNumber(1)
  set viewer($1.Viewer value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasViewer() => $_has(0);
  @$pb.TagNumber(1)
  void clearViewer() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.Viewer ensureViewer() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FuzzyDateInput extends $pb.GeneratedMessage {
  factory FuzzyDateInput({
    $core.int? year,
    $core.int? month,
    $core.int? day,
  }) {
    final result = FuzzyDateInput._();
    if (year != null) result.year = year;
    if (month != null) result.month = month;
    if (day != null) result.day = day;
    return result;
  }

  FuzzyDateInput._();

  factory FuzzyDateInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FuzzyDateInput()..mergeFromBuffer(data, registry);
  factory FuzzyDateInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FuzzyDateInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FuzzyDateInput',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FuzzyDateInput.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'year')
    ..aI(2, _omitFieldNames ? '' : 'month')
    ..aI(3, _omitFieldNames ? '' : 'day')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FuzzyDateInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FuzzyDateInput copyWith(void Function(FuzzyDateInput) updates) =>
      super.copyWith((message) => updates(message as FuzzyDateInput))
          as FuzzyDateInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FuzzyDateInput() / FuzzyDateInput.new instead')
  static FuzzyDateInput create() => FuzzyDateInput._();
  static $pb.GeneratedMessage $_createMessage() => FuzzyDateInput._();
  @$core.override
  FuzzyDateInput createEmptyInstance() => FuzzyDateInput._();
  @$core.pragma('dart2js:noInline')
  static FuzzyDateInput getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FuzzyDateInput>(
          FuzzyDateInput.$_createMessage);
  static FuzzyDateInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get year => $_getIZ(0);
  @$pb.TagNumber(1)
  set year($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasYear() => $_has(0);
  @$pb.TagNumber(1)
  void clearYear() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get month => $_getIZ(1);
  @$pb.TagNumber(2)
  set month($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMonth() => $_has(1);
  @$pb.TagNumber(2)
  void clearMonth() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get day => $_getIZ(2);
  @$pb.TagNumber(3)
  set day($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDay() => $_has(2);
  @$pb.TagNumber(3)
  void clearDay() => $_clearField(3);
}

class CustomListsInput extends $pb.GeneratedMessage {
  factory CustomListsInput({
    $core.Iterable<$core.String>? customLists,
  }) {
    final result = CustomListsInput._();
    if (customLists != null) result.customLists.addAll(customLists);
    return result;
  }

  CustomListsInput._();

  factory CustomListsInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CustomListsInput()..mergeFromBuffer(data, registry);
  factory CustomListsInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CustomListsInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CustomListsInput',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: CustomListsInput.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'customLists')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CustomListsInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CustomListsInput copyWith(void Function(CustomListsInput) updates) =>
      super.copyWith((message) => updates(message as CustomListsInput))
          as CustomListsInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CustomListsInput() / CustomListsInput.new instead')
  static CustomListsInput create() => CustomListsInput._();
  static $pb.GeneratedMessage $_createMessage() => CustomListsInput._();
  @$core.override
  CustomListsInput createEmptyInstance() => CustomListsInput._();
  @$core.pragma('dart2js:noInline')
  static CustomListsInput getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CustomListsInput>(
          CustomListsInput.$_createMessage);
  static CustomListsInput? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get customLists => $_getList(0);
}

class SaveMediaListEntryRequest extends $pb.GeneratedMessage {
  factory SaveMediaListEntryRequest({
    $core.int? mediaId,
    $core.int? progress,
    $core.String? status,
    $core.double? score,
    FuzzyDateInput? startedAt,
    FuzzyDateInput? completedAt,
    $core.int? progressVolumes,
    $core.int? repeat,
    $core.bool? private,
    $core.bool? hiddenFromStatusLists,
    $core.String? notes,
    CustomListsInput? customLists,
  }) {
    final result = SaveMediaListEntryRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    if (progress != null) result.progress = progress;
    if (status != null) result.status = status;
    if (score != null) result.score = score;
    if (startedAt != null) result.startedAt = startedAt;
    if (completedAt != null) result.completedAt = completedAt;
    if (progressVolumes != null) result.progressVolumes = progressVolumes;
    if (repeat != null) result.repeat = repeat;
    if (private != null) result.private = private;
    if (hiddenFromStatusLists != null)
      result.hiddenFromStatusLists = hiddenFromStatusLists;
    if (notes != null) result.notes = notes;
    if (customLists != null) result.customLists = customLists;
    return result;
  }

  SaveMediaListEntryRequest._();

  factory SaveMediaListEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMediaListEntryRequest()..mergeFromBuffer(data, registry);
  factory SaveMediaListEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMediaListEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveMediaListEntryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveMediaListEntryRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..aI(2, _omitFieldNames ? '' : 'progress')
    ..aOS(3, _omitFieldNames ? '' : 'status')
    ..aD(4, _omitFieldNames ? '' : 'score')
    ..aOM<FuzzyDateInput>(5, _omitFieldNames ? '' : 'startedAt',
        subBuilder: FuzzyDateInput.$_createMessage)
    ..aOM<FuzzyDateInput>(6, _omitFieldNames ? '' : 'completedAt',
        subBuilder: FuzzyDateInput.$_createMessage)
    ..aI(7, _omitFieldNames ? '' : 'progressVolumes')
    ..aI(8, _omitFieldNames ? '' : 'repeat')
    ..aOB(9, _omitFieldNames ? '' : 'private')
    ..aOB(10, _omitFieldNames ? '' : 'hiddenFromStatusLists')
    ..aOS(11, _omitFieldNames ? '' : 'notes')
    ..aOM<CustomListsInput>(12, _omitFieldNames ? '' : 'customLists',
        subBuilder: CustomListsInput.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMediaListEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMediaListEntryRequest copyWith(
          void Function(SaveMediaListEntryRequest) updates) =>
      super.copyWith((message) => updates(message as SaveMediaListEntryRequest))
          as SaveMediaListEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveMediaListEntryRequest() / SaveMediaListEntryRequest.new instead')
  static SaveMediaListEntryRequest create() => SaveMediaListEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveMediaListEntryRequest._();
  @$core.override
  SaveMediaListEntryRequest createEmptyInstance() =>
      SaveMediaListEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveMediaListEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveMediaListEntryRequest>(
          SaveMediaListEntryRequest.$_createMessage);
  static SaveMediaListEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get progress => $_getIZ(1);
  @$pb.TagNumber(2)
  set progress($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProgress() => $_has(1);
  @$pb.TagNumber(2)
  void clearProgress() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get status => $_getSZ(2);
  @$pb.TagNumber(3)
  set status($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get score => $_getN(3);
  @$pb.TagNumber(4)
  set score($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasScore() => $_has(3);
  @$pb.TagNumber(4)
  void clearScore() => $_clearField(4);

  @$pb.TagNumber(5)
  FuzzyDateInput get startedAt => $_getN(4);
  @$pb.TagNumber(5)
  set startedAt(FuzzyDateInput value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasStartedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearStartedAt() => $_clearField(5);
  @$pb.TagNumber(5)
  FuzzyDateInput ensureStartedAt() => $_ensure(4);

  @$pb.TagNumber(6)
  FuzzyDateInput get completedAt => $_getN(5);
  @$pb.TagNumber(6)
  set completedAt(FuzzyDateInput value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasCompletedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearCompletedAt() => $_clearField(6);
  @$pb.TagNumber(6)
  FuzzyDateInput ensureCompletedAt() => $_ensure(5);

  @$pb.TagNumber(7)
  $core.int get progressVolumes => $_getIZ(6);
  @$pb.TagNumber(7)
  set progressVolumes($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasProgressVolumes() => $_has(6);
  @$pb.TagNumber(7)
  void clearProgressVolumes() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get repeat => $_getIZ(7);
  @$pb.TagNumber(8)
  set repeat($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasRepeat() => $_has(7);
  @$pb.TagNumber(8)
  void clearRepeat() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get private => $_getBF(8);
  @$pb.TagNumber(9)
  set private($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPrivate() => $_has(8);
  @$pb.TagNumber(9)
  void clearPrivate() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get hiddenFromStatusLists => $_getBF(9);
  @$pb.TagNumber(10)
  set hiddenFromStatusLists($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasHiddenFromStatusLists() => $_has(9);
  @$pb.TagNumber(10)
  void clearHiddenFromStatusLists() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get notes => $_getSZ(10);
  @$pb.TagNumber(11)
  set notes($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasNotes() => $_has(10);
  @$pb.TagNumber(11)
  void clearNotes() => $_clearField(11);

  @$pb.TagNumber(12)
  CustomListsInput get customLists => $_getN(11);
  @$pb.TagNumber(12)
  set customLists(CustomListsInput value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasCustomLists() => $_has(11);
  @$pb.TagNumber(12)
  void clearCustomLists() => $_clearField(12);
  @$pb.TagNumber(12)
  CustomListsInput ensureCustomLists() => $_ensure(11);
}

class SaveMediaListEntryResponse extends $pb.GeneratedMessage {
  factory SaveMediaListEntryResponse({
    $2.MediaListEntry? entry,
    $core.String? error,
  }) {
    final result = SaveMediaListEntryResponse._();
    if (entry != null) result.entry = entry;
    if (error != null) result.error = error;
    return result;
  }

  SaveMediaListEntryResponse._();

  factory SaveMediaListEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMediaListEntryResponse()..mergeFromBuffer(data, registry);
  factory SaveMediaListEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMediaListEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveMediaListEntryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveMediaListEntryResponse.$_createMessage)
    ..aOM<$2.MediaListEntry>(1, _omitFieldNames ? '' : 'entry',
        subBuilder: $2.MediaListEntry.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMediaListEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMediaListEntryResponse copyWith(
          void Function(SaveMediaListEntryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SaveMediaListEntryResponse))
          as SaveMediaListEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveMediaListEntryResponse() / SaveMediaListEntryResponse.new instead')
  static SaveMediaListEntryResponse create() => SaveMediaListEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveMediaListEntryResponse._();
  @$core.override
  SaveMediaListEntryResponse createEmptyInstance() =>
      SaveMediaListEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveMediaListEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveMediaListEntryResponse>(
          SaveMediaListEntryResponse.$_createMessage);
  static SaveMediaListEntryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $2.MediaListEntry get entry => $_getN(0);
  @$pb.TagNumber(1)
  set entry($2.MediaListEntry value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEntry() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntry() => $_clearField(1);
  @$pb.TagNumber(1)
  $2.MediaListEntry ensureEntry() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchMediaDetailsRequest extends $pb.GeneratedMessage {
  factory FetchMediaDetailsRequest({
    $core.int? mediaId,
  }) {
    final result = FetchMediaDetailsRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    return result;
  }

  FetchMediaDetailsRequest._();

  factory FetchMediaDetailsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaDetailsRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaDetailsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaDetailsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaDetailsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaDetailsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaDetailsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaDetailsRequest copyWith(
          void Function(FetchMediaDetailsRequest) updates) =>
      super.copyWith((message) => updates(message as FetchMediaDetailsRequest))
          as FetchMediaDetailsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaDetailsRequest() / FetchMediaDetailsRequest.new instead')
  static FetchMediaDetailsRequest create() => FetchMediaDetailsRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaDetailsRequest._();
  @$core.override
  FetchMediaDetailsRequest createEmptyInstance() =>
      FetchMediaDetailsRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaDetailsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaDetailsRequest>(
          FetchMediaDetailsRequest.$_createMessage);
  static FetchMediaDetailsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);
}

class FetchMediaDetailsResponse extends $pb.GeneratedMessage {
  factory FetchMediaDetailsResponse({
    $3.Media? media,
    $core.String? error,
  }) {
    final result = FetchMediaDetailsResponse._();
    if (media != null) result.media = media;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaDetailsResponse._();

  factory FetchMediaDetailsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaDetailsResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaDetailsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaDetailsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaDetailsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaDetailsResponse.$_createMessage)
    ..aOM<$3.Media>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $3.Media.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaDetailsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaDetailsResponse copyWith(
          void Function(FetchMediaDetailsResponse) updates) =>
      super.copyWith((message) => updates(message as FetchMediaDetailsResponse))
          as FetchMediaDetailsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaDetailsResponse() / FetchMediaDetailsResponse.new instead')
  static FetchMediaDetailsResponse create() => FetchMediaDetailsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaDetailsResponse._();
  @$core.override
  FetchMediaDetailsResponse createEmptyInstance() =>
      FetchMediaDetailsResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaDetailsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaDetailsResponse>(
          FetchMediaDetailsResponse.$_createMessage);
  static FetchMediaDetailsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $3.Media get media => $_getN(0);
  @$pb.TagNumber(1)
  set media($3.Media value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMedia() => $_has(0);
  @$pb.TagNumber(1)
  void clearMedia() => $_clearField(1);
  @$pb.TagNumber(1)
  $3.Media ensureMedia() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchMediaStaffRequest extends $pb.GeneratedMessage {
  factory FetchMediaStaffRequest({
    $core.int? mediaId,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = FetchMediaStaffRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  FetchMediaStaffRequest._();

  factory FetchMediaStaffRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaStaffRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaStaffRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaStaffRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaStaffRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaStaffRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaStaffRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaStaffRequest copyWith(
          void Function(FetchMediaStaffRequest) updates) =>
      super.copyWith((message) => updates(message as FetchMediaStaffRequest))
          as FetchMediaStaffRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaStaffRequest() / FetchMediaStaffRequest.new instead')
  static FetchMediaStaffRequest create() => FetchMediaStaffRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaStaffRequest._();
  @$core.override
  FetchMediaStaffRequest createEmptyInstance() => FetchMediaStaffRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaStaffRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaStaffRequest>(
          FetchMediaStaffRequest.$_createMessage);
  static FetchMediaStaffRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);
}

class FetchMediaStaffResponse extends $pb.GeneratedMessage {
  factory FetchMediaStaffResponse({
    $3.Media? media,
    $core.String? error,
  }) {
    final result = FetchMediaStaffResponse._();
    if (media != null) result.media = media;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaStaffResponse._();

  factory FetchMediaStaffResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaStaffResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaStaffResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaStaffResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaStaffResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaStaffResponse.$_createMessage)
    ..aOM<$3.Media>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $3.Media.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaStaffResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaStaffResponse copyWith(
          void Function(FetchMediaStaffResponse) updates) =>
      super.copyWith((message) => updates(message as FetchMediaStaffResponse))
          as FetchMediaStaffResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaStaffResponse() / FetchMediaStaffResponse.new instead')
  static FetchMediaStaffResponse create() => FetchMediaStaffResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaStaffResponse._();
  @$core.override
  FetchMediaStaffResponse createEmptyInstance() => FetchMediaStaffResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaStaffResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaStaffResponse>(
          FetchMediaStaffResponse.$_createMessage);
  static FetchMediaStaffResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $3.Media get media => $_getN(0);
  @$pb.TagNumber(1)
  set media($3.Media value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMedia() => $_has(0);
  @$pb.TagNumber(1)
  void clearMedia() => $_clearField(1);
  @$pb.TagNumber(1)
  $3.Media ensureMedia() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchMediaCharactersRequest extends $pb.GeneratedMessage {
  factory FetchMediaCharactersRequest({
    $core.int? mediaId,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = FetchMediaCharactersRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  FetchMediaCharactersRequest._();

  factory FetchMediaCharactersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaCharactersRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaCharactersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaCharactersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaCharactersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaCharactersRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaCharactersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaCharactersRequest copyWith(
          void Function(FetchMediaCharactersRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FetchMediaCharactersRequest))
          as FetchMediaCharactersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaCharactersRequest() / FetchMediaCharactersRequest.new instead')
  static FetchMediaCharactersRequest create() =>
      FetchMediaCharactersRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaCharactersRequest._();
  @$core.override
  FetchMediaCharactersRequest createEmptyInstance() =>
      FetchMediaCharactersRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaCharactersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaCharactersRequest>(
          FetchMediaCharactersRequest.$_createMessage);
  static FetchMediaCharactersRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);
}

class FetchMediaCharactersResponse extends $pb.GeneratedMessage {
  factory FetchMediaCharactersResponse({
    $3.Media? media,
    $core.String? error,
  }) {
    final result = FetchMediaCharactersResponse._();
    if (media != null) result.media = media;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaCharactersResponse._();

  factory FetchMediaCharactersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaCharactersResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaCharactersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaCharactersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaCharactersResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaCharactersResponse.$_createMessage)
    ..aOM<$3.Media>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $3.Media.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaCharactersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaCharactersResponse copyWith(
          void Function(FetchMediaCharactersResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FetchMediaCharactersResponse))
          as FetchMediaCharactersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaCharactersResponse() / FetchMediaCharactersResponse.new instead')
  static FetchMediaCharactersResponse create() =>
      FetchMediaCharactersResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaCharactersResponse._();
  @$core.override
  FetchMediaCharactersResponse createEmptyInstance() =>
      FetchMediaCharactersResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaCharactersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaCharactersResponse>(
          FetchMediaCharactersResponse.$_createMessage);
  static FetchMediaCharactersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $3.Media get media => $_getN(0);
  @$pb.TagNumber(1)
  set media($3.Media value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMedia() => $_has(0);
  @$pb.TagNumber(1)
  void clearMedia() => $_clearField(1);
  @$pb.TagNumber(1)
  $3.Media ensureMedia() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchMediaRecommendationsRequest extends $pb.GeneratedMessage {
  factory FetchMediaRecommendationsRequest({
    $core.int? mediaId,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = FetchMediaRecommendationsRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  FetchMediaRecommendationsRequest._();

  factory FetchMediaRecommendationsRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaRecommendationsRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaRecommendationsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaRecommendationsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaRecommendationsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaRecommendationsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaRecommendationsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaRecommendationsRequest copyWith(
          void Function(FetchMediaRecommendationsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FetchMediaRecommendationsRequest))
          as FetchMediaRecommendationsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaRecommendationsRequest() / FetchMediaRecommendationsRequest.new instead')
  static FetchMediaRecommendationsRequest create() =>
      FetchMediaRecommendationsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaRecommendationsRequest._();
  @$core.override
  FetchMediaRecommendationsRequest createEmptyInstance() =>
      FetchMediaRecommendationsRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaRecommendationsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaRecommendationsRequest>(
          FetchMediaRecommendationsRequest.$_createMessage);
  static FetchMediaRecommendationsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);
}

class FetchMediaRecommendationsResponse extends $pb.GeneratedMessage {
  factory FetchMediaRecommendationsResponse({
    $3.Media? media,
    $core.String? error,
  }) {
    final result = FetchMediaRecommendationsResponse._();
    if (media != null) result.media = media;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaRecommendationsResponse._();

  factory FetchMediaRecommendationsResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaRecommendationsResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaRecommendationsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaRecommendationsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaRecommendationsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaRecommendationsResponse.$_createMessage)
    ..aOM<$3.Media>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $3.Media.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaRecommendationsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaRecommendationsResponse copyWith(
          void Function(FetchMediaRecommendationsResponse) updates) =>
      super.copyWith((message) =>
              updates(message as FetchMediaRecommendationsResponse))
          as FetchMediaRecommendationsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaRecommendationsResponse() / FetchMediaRecommendationsResponse.new instead')
  static FetchMediaRecommendationsResponse create() =>
      FetchMediaRecommendationsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaRecommendationsResponse._();
  @$core.override
  FetchMediaRecommendationsResponse createEmptyInstance() =>
      FetchMediaRecommendationsResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaRecommendationsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaRecommendationsResponse>(
          FetchMediaRecommendationsResponse.$_createMessage);
  static FetchMediaRecommendationsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $3.Media get media => $_getN(0);
  @$pb.TagNumber(1)
  set media($3.Media value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMedia() => $_has(0);
  @$pb.TagNumber(1)
  void clearMedia() => $_clearField(1);
  @$pb.TagNumber(1)
  $3.Media ensureMedia() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ToggleFavouriteAnimeRequest extends $pb.GeneratedMessage {
  factory ToggleFavouriteAnimeRequest({
    $core.int? animeId,
  }) {
    final result = ToggleFavouriteAnimeRequest._();
    if (animeId != null) result.animeId = animeId;
    return result;
  }

  ToggleFavouriteAnimeRequest._();

  factory ToggleFavouriteAnimeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteAnimeRequest()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteAnimeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteAnimeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteAnimeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteAnimeRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'animeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteAnimeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteAnimeRequest copyWith(
          void Function(ToggleFavouriteAnimeRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteAnimeRequest))
          as ToggleFavouriteAnimeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteAnimeRequest() / ToggleFavouriteAnimeRequest.new instead')
  static ToggleFavouriteAnimeRequest create() =>
      ToggleFavouriteAnimeRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteAnimeRequest._();
  @$core.override
  ToggleFavouriteAnimeRequest createEmptyInstance() =>
      ToggleFavouriteAnimeRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteAnimeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteAnimeRequest>(
          ToggleFavouriteAnimeRequest.$_createMessage);
  static ToggleFavouriteAnimeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get animeId => $_getIZ(0);
  @$pb.TagNumber(1)
  set animeId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAnimeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAnimeId() => $_clearField(1);
}

class ToggleFavouriteAnimeResponse extends $pb.GeneratedMessage {
  factory ToggleFavouriteAnimeResponse({
    $core.int? animeId,
    $core.bool? isFavourite,
    $core.String? error,
  }) {
    final result = ToggleFavouriteAnimeResponse._();
    if (animeId != null) result.animeId = animeId;
    if (isFavourite != null) result.isFavourite = isFavourite;
    if (error != null) result.error = error;
    return result;
  }

  ToggleFavouriteAnimeResponse._();

  factory ToggleFavouriteAnimeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteAnimeResponse()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteAnimeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteAnimeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteAnimeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteAnimeResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'animeId')
    ..aOB(2, _omitFieldNames ? '' : 'isFavourite')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteAnimeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteAnimeResponse copyWith(
          void Function(ToggleFavouriteAnimeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteAnimeResponse))
          as ToggleFavouriteAnimeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteAnimeResponse() / ToggleFavouriteAnimeResponse.new instead')
  static ToggleFavouriteAnimeResponse create() =>
      ToggleFavouriteAnimeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteAnimeResponse._();
  @$core.override
  ToggleFavouriteAnimeResponse createEmptyInstance() =>
      ToggleFavouriteAnimeResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteAnimeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteAnimeResponse>(
          ToggleFavouriteAnimeResponse.$_createMessage);
  static ToggleFavouriteAnimeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get animeId => $_getIZ(0);
  @$pb.TagNumber(1)
  set animeId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAnimeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAnimeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isFavourite => $_getBF(1);
  @$pb.TagNumber(2)
  set isFavourite($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsFavourite() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsFavourite() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class ToggleFavouriteMangaRequest extends $pb.GeneratedMessage {
  factory ToggleFavouriteMangaRequest({
    $core.int? mangaId,
  }) {
    final result = ToggleFavouriteMangaRequest._();
    if (mangaId != null) result.mangaId = mangaId;
    return result;
  }

  ToggleFavouriteMangaRequest._();

  factory ToggleFavouriteMangaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteMangaRequest()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteMangaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteMangaRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteMangaRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteMangaRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mangaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteMangaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteMangaRequest copyWith(
          void Function(ToggleFavouriteMangaRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteMangaRequest))
          as ToggleFavouriteMangaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteMangaRequest() / ToggleFavouriteMangaRequest.new instead')
  static ToggleFavouriteMangaRequest create() =>
      ToggleFavouriteMangaRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteMangaRequest._();
  @$core.override
  ToggleFavouriteMangaRequest createEmptyInstance() =>
      ToggleFavouriteMangaRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteMangaRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteMangaRequest>(
          ToggleFavouriteMangaRequest.$_createMessage);
  static ToggleFavouriteMangaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mangaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mangaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMangaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMangaId() => $_clearField(1);
}

class ToggleFavouriteMangaResponse extends $pb.GeneratedMessage {
  factory ToggleFavouriteMangaResponse({
    $core.int? mangaId,
    $core.bool? isFavourite,
    $core.String? error,
  }) {
    final result = ToggleFavouriteMangaResponse._();
    if (mangaId != null) result.mangaId = mangaId;
    if (isFavourite != null) result.isFavourite = isFavourite;
    if (error != null) result.error = error;
    return result;
  }

  ToggleFavouriteMangaResponse._();

  factory ToggleFavouriteMangaResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteMangaResponse()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteMangaResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteMangaResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteMangaResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteMangaResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mangaId')
    ..aOB(2, _omitFieldNames ? '' : 'isFavourite')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteMangaResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteMangaResponse copyWith(
          void Function(ToggleFavouriteMangaResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteMangaResponse))
          as ToggleFavouriteMangaResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteMangaResponse() / ToggleFavouriteMangaResponse.new instead')
  static ToggleFavouriteMangaResponse create() =>
      ToggleFavouriteMangaResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteMangaResponse._();
  @$core.override
  ToggleFavouriteMangaResponse createEmptyInstance() =>
      ToggleFavouriteMangaResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteMangaResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteMangaResponse>(
          ToggleFavouriteMangaResponse.$_createMessage);
  static ToggleFavouriteMangaResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mangaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mangaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMangaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMangaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isFavourite => $_getBF(1);
  @$pb.TagNumber(2)
  set isFavourite($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsFavourite() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsFavourite() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class ToggleActivityLikeRequest extends $pb.GeneratedMessage {
  factory ToggleActivityLikeRequest({
    $core.int? activityId,
  }) {
    final result = ToggleActivityLikeRequest._();
    if (activityId != null) result.activityId = activityId;
    return result;
  }

  ToggleActivityLikeRequest._();

  factory ToggleActivityLikeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityLikeRequest()..mergeFromBuffer(data, registry);
  factory ToggleActivityLikeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityLikeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleActivityLikeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleActivityLikeRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'activityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityLikeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityLikeRequest copyWith(
          void Function(ToggleActivityLikeRequest) updates) =>
      super.copyWith((message) => updates(message as ToggleActivityLikeRequest))
          as ToggleActivityLikeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleActivityLikeRequest() / ToggleActivityLikeRequest.new instead')
  static ToggleActivityLikeRequest create() => ToggleActivityLikeRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleActivityLikeRequest._();
  @$core.override
  ToggleActivityLikeRequest createEmptyInstance() =>
      ToggleActivityLikeRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleActivityLikeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleActivityLikeRequest>(
          ToggleActivityLikeRequest.$_createMessage);
  static ToggleActivityLikeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get activityId => $_getIZ(0);
  @$pb.TagNumber(1)
  set activityId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActivityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivityId() => $_clearField(1);
}

class ToggleActivityLikeResponse extends $pb.GeneratedMessage {
  factory ToggleActivityLikeResponse({
    $core.int? activityId,
    $core.Iterable<$core.int>? likedUserIds,
    $core.String? error,
  }) {
    final result = ToggleActivityLikeResponse._();
    if (activityId != null) result.activityId = activityId;
    if (likedUserIds != null) result.likedUserIds.addAll(likedUserIds);
    if (error != null) result.error = error;
    return result;
  }

  ToggleActivityLikeResponse._();

  factory ToggleActivityLikeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityLikeResponse()..mergeFromBuffer(data, registry);
  factory ToggleActivityLikeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityLikeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleActivityLikeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleActivityLikeResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'activityId')
    ..p<$core.int>(2, _omitFieldNames ? '' : 'likedUserIds', $pb.PbFieldType.K3)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityLikeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityLikeResponse copyWith(
          void Function(ToggleActivityLikeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleActivityLikeResponse))
          as ToggleActivityLikeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleActivityLikeResponse() / ToggleActivityLikeResponse.new instead')
  static ToggleActivityLikeResponse create() => ToggleActivityLikeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleActivityLikeResponse._();
  @$core.override
  ToggleActivityLikeResponse createEmptyInstance() =>
      ToggleActivityLikeResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleActivityLikeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleActivityLikeResponse>(
          ToggleActivityLikeResponse.$_createMessage);
  static ToggleActivityLikeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get activityId => $_getIZ(0);
  @$pb.TagNumber(1)
  set activityId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActivityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get likedUserIds => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class DeleteMediaListEntryRequest extends $pb.GeneratedMessage {
  factory DeleteMediaListEntryRequest({
    $core.int? entryId,
  }) {
    final result = DeleteMediaListEntryRequest._();
    if (entryId != null) result.entryId = entryId;
    return result;
  }

  DeleteMediaListEntryRequest._();

  factory DeleteMediaListEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMediaListEntryRequest()..mergeFromBuffer(data, registry);
  factory DeleteMediaListEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMediaListEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMediaListEntryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: DeleteMediaListEntryRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'entryId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMediaListEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMediaListEntryRequest copyWith(
          void Function(DeleteMediaListEntryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteMediaListEntryRequest))
          as DeleteMediaListEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteMediaListEntryRequest() / DeleteMediaListEntryRequest.new instead')
  static DeleteMediaListEntryRequest create() =>
      DeleteMediaListEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteMediaListEntryRequest._();
  @$core.override
  DeleteMediaListEntryRequest createEmptyInstance() =>
      DeleteMediaListEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteMediaListEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMediaListEntryRequest>(
          DeleteMediaListEntryRequest.$_createMessage);
  static DeleteMediaListEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get entryId => $_getIZ(0);
  @$pb.TagNumber(1)
  set entryId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);
}

class DeleteMediaListEntryResponse extends $pb.GeneratedMessage {
  factory DeleteMediaListEntryResponse({
    $core.int? entryId,
    $core.bool? deleted,
    $core.String? error,
  }) {
    final result = DeleteMediaListEntryResponse._();
    if (entryId != null) result.entryId = entryId;
    if (deleted != null) result.deleted = deleted;
    if (error != null) result.error = error;
    return result;
  }

  DeleteMediaListEntryResponse._();

  factory DeleteMediaListEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMediaListEntryResponse()..mergeFromBuffer(data, registry);
  factory DeleteMediaListEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMediaListEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMediaListEntryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: DeleteMediaListEntryResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'entryId')
    ..aOB(2, _omitFieldNames ? '' : 'deleted')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMediaListEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMediaListEntryResponse copyWith(
          void Function(DeleteMediaListEntryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteMediaListEntryResponse))
          as DeleteMediaListEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteMediaListEntryResponse() / DeleteMediaListEntryResponse.new instead')
  static DeleteMediaListEntryResponse create() =>
      DeleteMediaListEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteMediaListEntryResponse._();
  @$core.override
  DeleteMediaListEntryResponse createEmptyInstance() =>
      DeleteMediaListEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteMediaListEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMediaListEntryResponse>(
          DeleteMediaListEntryResponse.$_createMessage);
  static DeleteMediaListEntryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get entryId => $_getIZ(0);
  @$pb.TagNumber(1)
  set entryId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get deleted => $_getBF(1);
  @$pb.TagNumber(2)
  set deleted($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeleted() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeleted() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchMediaReviewsRequest extends $pb.GeneratedMessage {
  factory FetchMediaReviewsRequest({
    $core.int? mediaId,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = FetchMediaReviewsRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  FetchMediaReviewsRequest._();

  factory FetchMediaReviewsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaReviewsRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaReviewsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaReviewsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaReviewsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaReviewsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaReviewsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaReviewsRequest copyWith(
          void Function(FetchMediaReviewsRequest) updates) =>
      super.copyWith((message) => updates(message as FetchMediaReviewsRequest))
          as FetchMediaReviewsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaReviewsRequest() / FetchMediaReviewsRequest.new instead')
  static FetchMediaReviewsRequest create() => FetchMediaReviewsRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaReviewsRequest._();
  @$core.override
  FetchMediaReviewsRequest createEmptyInstance() =>
      FetchMediaReviewsRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaReviewsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaReviewsRequest>(
          FetchMediaReviewsRequest.$_createMessage);
  static FetchMediaReviewsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);
}

class FetchMediaReviewsResponse extends $pb.GeneratedMessage {
  factory FetchMediaReviewsResponse({
    $3.Media? media,
    $core.String? error,
  }) {
    final result = FetchMediaReviewsResponse._();
    if (media != null) result.media = media;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaReviewsResponse._();

  factory FetchMediaReviewsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaReviewsResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaReviewsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaReviewsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaReviewsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaReviewsResponse.$_createMessage)
    ..aOM<$3.Media>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $3.Media.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaReviewsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaReviewsResponse copyWith(
          void Function(FetchMediaReviewsResponse) updates) =>
      super.copyWith((message) => updates(message as FetchMediaReviewsResponse))
          as FetchMediaReviewsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaReviewsResponse() / FetchMediaReviewsResponse.new instead')
  static FetchMediaReviewsResponse create() => FetchMediaReviewsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaReviewsResponse._();
  @$core.override
  FetchMediaReviewsResponse createEmptyInstance() =>
      FetchMediaReviewsResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaReviewsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaReviewsResponse>(
          FetchMediaReviewsResponse.$_createMessage);
  static FetchMediaReviewsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $3.Media get media => $_getN(0);
  @$pb.TagNumber(1)
  set media($3.Media value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMedia() => $_has(0);
  @$pb.TagNumber(1)
  void clearMedia() => $_clearField(1);
  @$pb.TagNumber(1)
  $3.Media ensureMedia() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class RateReviewRequest extends $pb.GeneratedMessage {
  factory RateReviewRequest({
    $core.int? reviewId,
    $4.ReviewUserRating? rating,
  }) {
    final result = RateReviewRequest._();
    if (reviewId != null) result.reviewId = reviewId;
    if (rating != null) result.rating = rating;
    return result;
  }

  RateReviewRequest._();

  factory RateReviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RateReviewRequest()..mergeFromBuffer(data, registry);
  factory RateReviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RateReviewRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RateReviewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: RateReviewRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'reviewId')
    ..aE<$4.ReviewUserRating>(2, _omitFieldNames ? '' : 'rating',
        enumValues: $4.ReviewUserRating.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RateReviewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RateReviewRequest copyWith(void Function(RateReviewRequest) updates) =>
      super.copyWith((message) => updates(message as RateReviewRequest))
          as RateReviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RateReviewRequest() / RateReviewRequest.new instead')
  static RateReviewRequest create() => RateReviewRequest._();
  static $pb.GeneratedMessage $_createMessage() => RateReviewRequest._();
  @$core.override
  RateReviewRequest createEmptyInstance() => RateReviewRequest._();
  @$core.pragma('dart2js:noInline')
  static RateReviewRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RateReviewRequest>(
          RateReviewRequest.$_createMessage);
  static RateReviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get reviewId => $_getIZ(0);
  @$pb.TagNumber(1)
  set reviewId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReviewId() => $_has(0);
  @$pb.TagNumber(1)
  void clearReviewId() => $_clearField(1);

  @$pb.TagNumber(2)
  $4.ReviewUserRating get rating => $_getN(1);
  @$pb.TagNumber(2)
  set rating($4.ReviewUserRating value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRating() => $_has(1);
  @$pb.TagNumber(2)
  void clearRating() => $_clearField(2);
}

class RateReviewResponse extends $pb.GeneratedMessage {
  factory RateReviewResponse({
    $4.ReviewNode? review,
    $core.String? error,
  }) {
    final result = RateReviewResponse._();
    if (review != null) result.review = review;
    if (error != null) result.error = error;
    return result;
  }

  RateReviewResponse._();

  factory RateReviewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RateReviewResponse()..mergeFromBuffer(data, registry);
  factory RateReviewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RateReviewResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RateReviewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: RateReviewResponse.$_createMessage)
    ..aOM<$4.ReviewNode>(1, _omitFieldNames ? '' : 'review',
        subBuilder: $4.ReviewNode.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RateReviewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RateReviewResponse copyWith(void Function(RateReviewResponse) updates) =>
      super.copyWith((message) => updates(message as RateReviewResponse))
          as RateReviewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RateReviewResponse() / RateReviewResponse.new instead')
  static RateReviewResponse create() => RateReviewResponse._();
  static $pb.GeneratedMessage $_createMessage() => RateReviewResponse._();
  @$core.override
  RateReviewResponse createEmptyInstance() => RateReviewResponse._();
  @$core.pragma('dart2js:noInline')
  static RateReviewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RateReviewResponse>(
          RateReviewResponse.$_createMessage);
  static RateReviewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $4.ReviewNode get review => $_getN(0);
  @$pb.TagNumber(1)
  set review($4.ReviewNode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReview() => $_has(0);
  @$pb.TagNumber(1)
  void clearReview() => $_clearField(1);
  @$pb.TagNumber(1)
  $4.ReviewNode ensureReview() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchMediaActivitiesRequest extends $pb.GeneratedMessage {
  factory FetchMediaActivitiesRequest({
    $core.int? mediaId,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = FetchMediaActivitiesRequest._();
    if (mediaId != null) result.mediaId = mediaId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  FetchMediaActivitiesRequest._();

  factory FetchMediaActivitiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaActivitiesRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaActivitiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaActivitiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaActivitiesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaActivitiesRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mediaId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaActivitiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaActivitiesRequest copyWith(
          void Function(FetchMediaActivitiesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FetchMediaActivitiesRequest))
          as FetchMediaActivitiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaActivitiesRequest() / FetchMediaActivitiesRequest.new instead')
  static FetchMediaActivitiesRequest create() =>
      FetchMediaActivitiesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaActivitiesRequest._();
  @$core.override
  FetchMediaActivitiesRequest createEmptyInstance() =>
      FetchMediaActivitiesRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaActivitiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaActivitiesRequest>(
          FetchMediaActivitiesRequest.$_createMessage);
  static FetchMediaActivitiesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mediaId => $_getIZ(0);
  @$pb.TagNumber(1)
  set mediaId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);
}

class FetchMediaActivitiesResponse extends $pb.GeneratedMessage {
  factory FetchMediaActivitiesResponse({
    $5.PageInfo? pageInfo,
    $core.Iterable<$6.ListActivity>? activities,
    $core.String? error,
  }) {
    final result = FetchMediaActivitiesResponse._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (activities != null) result.activities.addAll(activities);
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaActivitiesResponse._();

  factory FetchMediaActivitiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaActivitiesResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaActivitiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaActivitiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaActivitiesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaActivitiesResponse.$_createMessage)
    ..aOM<$5.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..pPM<$6.ListActivity>(2, _omitFieldNames ? '' : 'activities',
        subBuilder: $6.ListActivity.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaActivitiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaActivitiesResponse copyWith(
          void Function(FetchMediaActivitiesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FetchMediaActivitiesResponse))
          as FetchMediaActivitiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaActivitiesResponse() / FetchMediaActivitiesResponse.new instead')
  static FetchMediaActivitiesResponse create() =>
      FetchMediaActivitiesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchMediaActivitiesResponse._();
  @$core.override
  FetchMediaActivitiesResponse createEmptyInstance() =>
      FetchMediaActivitiesResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaActivitiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaActivitiesResponse>(
          FetchMediaActivitiesResponse.$_createMessage);
  static FetchMediaActivitiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $5.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($5.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $5.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$6.ListActivity> get activities => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchStudioDetailsRequest extends $pb.GeneratedMessage {
  factory FetchStudioDetailsRequest({
    $core.int? studioId,
    $core.int? page,
  }) {
    final result = FetchStudioDetailsRequest._();
    if (studioId != null) result.studioId = studioId;
    if (page != null) result.page = page;
    return result;
  }

  FetchStudioDetailsRequest._();

  factory FetchStudioDetailsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioDetailsRequest()..mergeFromBuffer(data, registry);
  factory FetchStudioDetailsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioDetailsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStudioDetailsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStudioDetailsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'studioId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioDetailsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioDetailsRequest copyWith(
          void Function(FetchStudioDetailsRequest) updates) =>
      super.copyWith((message) => updates(message as FetchStudioDetailsRequest))
          as FetchStudioDetailsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStudioDetailsRequest() / FetchStudioDetailsRequest.new instead')
  static FetchStudioDetailsRequest create() => FetchStudioDetailsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchStudioDetailsRequest._();
  @$core.override
  FetchStudioDetailsRequest createEmptyInstance() =>
      FetchStudioDetailsRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchStudioDetailsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStudioDetailsRequest>(
          FetchStudioDetailsRequest.$_createMessage);
  static FetchStudioDetailsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get studioId => $_getIZ(0);
  @$pb.TagNumber(1)
  set studioId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStudioId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStudioId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);
}

class FetchStudioDetailsResponse extends $pb.GeneratedMessage {
  factory FetchStudioDetailsResponse({
    $7.Studio? studio,
    $core.String? error,
  }) {
    final result = FetchStudioDetailsResponse._();
    if (studio != null) result.studio = studio;
    if (error != null) result.error = error;
    return result;
  }

  FetchStudioDetailsResponse._();

  factory FetchStudioDetailsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioDetailsResponse()..mergeFromBuffer(data, registry);
  factory FetchStudioDetailsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioDetailsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStudioDetailsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStudioDetailsResponse.$_createMessage)
    ..aOM<$7.Studio>(1, _omitFieldNames ? '' : 'studio',
        subBuilder: $7.Studio.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioDetailsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioDetailsResponse copyWith(
          void Function(FetchStudioDetailsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FetchStudioDetailsResponse))
          as FetchStudioDetailsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStudioDetailsResponse() / FetchStudioDetailsResponse.new instead')
  static FetchStudioDetailsResponse create() => FetchStudioDetailsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchStudioDetailsResponse._();
  @$core.override
  FetchStudioDetailsResponse createEmptyInstance() =>
      FetchStudioDetailsResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchStudioDetailsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStudioDetailsResponse>(
          FetchStudioDetailsResponse.$_createMessage);
  static FetchStudioDetailsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $7.Studio get studio => $_getN(0);
  @$pb.TagNumber(1)
  set studio($7.Studio value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStudio() => $_has(0);
  @$pb.TagNumber(1)
  void clearStudio() => $_clearField(1);
  @$pb.TagNumber(1)
  $7.Studio ensureStudio() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ToggleFavouriteStudioRequest extends $pb.GeneratedMessage {
  factory ToggleFavouriteStudioRequest({
    $core.int? studioId,
  }) {
    final result = ToggleFavouriteStudioRequest._();
    if (studioId != null) result.studioId = studioId;
    return result;
  }

  ToggleFavouriteStudioRequest._();

  factory ToggleFavouriteStudioRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStudioRequest()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteStudioRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStudioRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteStudioRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteStudioRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'studioId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStudioRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStudioRequest copyWith(
          void Function(ToggleFavouriteStudioRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteStudioRequest))
          as ToggleFavouriteStudioRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteStudioRequest() / ToggleFavouriteStudioRequest.new instead')
  static ToggleFavouriteStudioRequest create() =>
      ToggleFavouriteStudioRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteStudioRequest._();
  @$core.override
  ToggleFavouriteStudioRequest createEmptyInstance() =>
      ToggleFavouriteStudioRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteStudioRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteStudioRequest>(
          ToggleFavouriteStudioRequest.$_createMessage);
  static ToggleFavouriteStudioRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get studioId => $_getIZ(0);
  @$pb.TagNumber(1)
  set studioId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStudioId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStudioId() => $_clearField(1);
}

class ToggleFavouriteStudioResponse extends $pb.GeneratedMessage {
  factory ToggleFavouriteStudioResponse({
    $core.int? studioId,
    $core.String? error,
  }) {
    final result = ToggleFavouriteStudioResponse._();
    if (studioId != null) result.studioId = studioId;
    if (error != null) result.error = error;
    return result;
  }

  ToggleFavouriteStudioResponse._();

  factory ToggleFavouriteStudioResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStudioResponse()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteStudioResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStudioResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteStudioResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteStudioResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'studioId')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStudioResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStudioResponse copyWith(
          void Function(ToggleFavouriteStudioResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteStudioResponse))
          as ToggleFavouriteStudioResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteStudioResponse() / ToggleFavouriteStudioResponse.new instead')
  static ToggleFavouriteStudioResponse create() =>
      ToggleFavouriteStudioResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteStudioResponse._();
  @$core.override
  ToggleFavouriteStudioResponse createEmptyInstance() =>
      ToggleFavouriteStudioResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteStudioResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteStudioResponse>(
          ToggleFavouriteStudioResponse.$_createMessage);
  static ToggleFavouriteStudioResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get studioId => $_getIZ(0);
  @$pb.TagNumber(1)
  set studioId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStudioId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStudioId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchStaffDetailsRequest extends $pb.GeneratedMessage {
  factory FetchStaffDetailsRequest({
    $core.int? staffId,
    $core.int? characterMediaPage,
    $core.int? staffMediaPage,
  }) {
    final result = FetchStaffDetailsRequest._();
    if (staffId != null) result.staffId = staffId;
    if (characterMediaPage != null)
      result.characterMediaPage = characterMediaPage;
    if (staffMediaPage != null) result.staffMediaPage = staffMediaPage;
    return result;
  }

  FetchStaffDetailsRequest._();

  factory FetchStaffDetailsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffDetailsRequest()..mergeFromBuffer(data, registry);
  factory FetchStaffDetailsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffDetailsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStaffDetailsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStaffDetailsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'staffId')
    ..aI(2, _omitFieldNames ? '' : 'characterMediaPage')
    ..aI(3, _omitFieldNames ? '' : 'staffMediaPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffDetailsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffDetailsRequest copyWith(
          void Function(FetchStaffDetailsRequest) updates) =>
      super.copyWith((message) => updates(message as FetchStaffDetailsRequest))
          as FetchStaffDetailsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStaffDetailsRequest() / FetchStaffDetailsRequest.new instead')
  static FetchStaffDetailsRequest create() => FetchStaffDetailsRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchStaffDetailsRequest._();
  @$core.override
  FetchStaffDetailsRequest createEmptyInstance() =>
      FetchStaffDetailsRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchStaffDetailsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStaffDetailsRequest>(
          FetchStaffDetailsRequest.$_createMessage);
  static FetchStaffDetailsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get staffId => $_getIZ(0);
  @$pb.TagNumber(1)
  set staffId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStaffId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStaffId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get characterMediaPage => $_getIZ(1);
  @$pb.TagNumber(2)
  set characterMediaPage($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCharacterMediaPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearCharacterMediaPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get staffMediaPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set staffMediaPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStaffMediaPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearStaffMediaPage() => $_clearField(3);
}

class FetchStaffDetailsResponse extends $pb.GeneratedMessage {
  factory FetchStaffDetailsResponse({
    $8.Staff? staff,
    $core.String? error,
  }) {
    final result = FetchStaffDetailsResponse._();
    if (staff != null) result.staff = staff;
    if (error != null) result.error = error;
    return result;
  }

  FetchStaffDetailsResponse._();

  factory FetchStaffDetailsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffDetailsResponse()..mergeFromBuffer(data, registry);
  factory FetchStaffDetailsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffDetailsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStaffDetailsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStaffDetailsResponse.$_createMessage)
    ..aOM<$8.Staff>(1, _omitFieldNames ? '' : 'staff',
        subBuilder: $8.Staff.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffDetailsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffDetailsResponse copyWith(
          void Function(FetchStaffDetailsResponse) updates) =>
      super.copyWith((message) => updates(message as FetchStaffDetailsResponse))
          as FetchStaffDetailsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStaffDetailsResponse() / FetchStaffDetailsResponse.new instead')
  static FetchStaffDetailsResponse create() => FetchStaffDetailsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchStaffDetailsResponse._();
  @$core.override
  FetchStaffDetailsResponse createEmptyInstance() =>
      FetchStaffDetailsResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchStaffDetailsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStaffDetailsResponse>(
          FetchStaffDetailsResponse.$_createMessage);
  static FetchStaffDetailsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $8.Staff get staff => $_getN(0);
  @$pb.TagNumber(1)
  set staff($8.Staff value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStaff() => $_has(0);
  @$pb.TagNumber(1)
  void clearStaff() => $_clearField(1);
  @$pb.TagNumber(1)
  $8.Staff ensureStaff() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ToggleFavouriteStaffRequest extends $pb.GeneratedMessage {
  factory ToggleFavouriteStaffRequest({
    $core.int? staffId,
  }) {
    final result = ToggleFavouriteStaffRequest._();
    if (staffId != null) result.staffId = staffId;
    return result;
  }

  ToggleFavouriteStaffRequest._();

  factory ToggleFavouriteStaffRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStaffRequest()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteStaffRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStaffRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteStaffRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteStaffRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'staffId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStaffRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStaffRequest copyWith(
          void Function(ToggleFavouriteStaffRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteStaffRequest))
          as ToggleFavouriteStaffRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteStaffRequest() / ToggleFavouriteStaffRequest.new instead')
  static ToggleFavouriteStaffRequest create() =>
      ToggleFavouriteStaffRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteStaffRequest._();
  @$core.override
  ToggleFavouriteStaffRequest createEmptyInstance() =>
      ToggleFavouriteStaffRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteStaffRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteStaffRequest>(
          ToggleFavouriteStaffRequest.$_createMessage);
  static ToggleFavouriteStaffRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get staffId => $_getIZ(0);
  @$pb.TagNumber(1)
  set staffId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStaffId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStaffId() => $_clearField(1);
}

class ToggleFavouriteStaffResponse extends $pb.GeneratedMessage {
  factory ToggleFavouriteStaffResponse({
    $core.int? staffId,
    $core.String? error,
  }) {
    final result = ToggleFavouriteStaffResponse._();
    if (staffId != null) result.staffId = staffId;
    if (error != null) result.error = error;
    return result;
  }

  ToggleFavouriteStaffResponse._();

  factory ToggleFavouriteStaffResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStaffResponse()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteStaffResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteStaffResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteStaffResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteStaffResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'staffId')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStaffResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteStaffResponse copyWith(
          void Function(ToggleFavouriteStaffResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteStaffResponse))
          as ToggleFavouriteStaffResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteStaffResponse() / ToggleFavouriteStaffResponse.new instead')
  static ToggleFavouriteStaffResponse create() =>
      ToggleFavouriteStaffResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteStaffResponse._();
  @$core.override
  ToggleFavouriteStaffResponse createEmptyInstance() =>
      ToggleFavouriteStaffResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteStaffResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteStaffResponse>(
          ToggleFavouriteStaffResponse.$_createMessage);
  static ToggleFavouriteStaffResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get staffId => $_getIZ(0);
  @$pb.TagNumber(1)
  set staffId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStaffId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStaffId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchTaxonomyResponse extends $pb.GeneratedMessage {
  factory FetchTaxonomyResponse({
    $core.Iterable<$core.String>? genres,
    $core.Iterable<$9.MediaTag>? tags,
    $core.String? error,
  }) {
    final result = FetchTaxonomyResponse._();
    if (genres != null) result.genres.addAll(genres);
    if (tags != null) result.tags.addAll(tags);
    if (error != null) result.error = error;
    return result;
  }

  FetchTaxonomyResponse._();

  factory FetchTaxonomyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchTaxonomyResponse()..mergeFromBuffer(data, registry);
  factory FetchTaxonomyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchTaxonomyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchTaxonomyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchTaxonomyResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'genres')
    ..pPM<$9.MediaTag>(2, _omitFieldNames ? '' : 'tags',
        subBuilder: $9.MediaTag.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchTaxonomyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchTaxonomyResponse copyWith(
          void Function(FetchTaxonomyResponse) updates) =>
      super.copyWith((message) => updates(message as FetchTaxonomyResponse))
          as FetchTaxonomyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchTaxonomyResponse() / FetchTaxonomyResponse.new instead')
  static FetchTaxonomyResponse create() => FetchTaxonomyResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchTaxonomyResponse._();
  @$core.override
  FetchTaxonomyResponse createEmptyInstance() => FetchTaxonomyResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchTaxonomyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchTaxonomyResponse>(
          FetchTaxonomyResponse.$_createMessage);
  static FetchTaxonomyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get genres => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$9.MediaTag> get tags => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchMediaSearchRequest extends $pb.GeneratedMessage {
  factory FetchMediaSearchRequest({
    $core.int? page,
    $core.String? query,
    $core.Iterable<$core.String>? sort,
    $core.String? type,
    $core.String? format,
    $core.String? formatNot,
    $core.Iterable<$core.String>? formatIn,
    $core.Iterable<$core.String>? formatNotIn,
    $core.String? status,
    $core.bool? onList,
    $core.int? minAverageScore,
    $core.int? maxAverageScore,
    $core.int? averageScore,
    $core.String? season,
    $core.int? startDate,
    $core.int? minStartDate,
    $core.int? maxStartDate,
    $core.int? episodes,
    $core.int? minEpisodes,
    $core.int? maxEpisodes,
    $core.int? duration,
    $core.int? minDuration,
    $core.int? maxDuration,
    $core.int? chapters,
    $core.int? minChapters,
    $core.int? maxChapters,
    $core.int? volumes,
    $core.int? minVolumes,
    $core.int? maxVolumes,
    $core.bool? isAdult,
    $core.Iterable<$core.String>? genreIn,
    $core.Iterable<$core.String>? genreNotIn,
    $core.Iterable<$core.String>? tagIn,
    $core.Iterable<$core.String>? tagNotIn,
    $core.int? minimumTagRank,
  }) {
    final result = FetchMediaSearchRequest._();
    if (page != null) result.page = page;
    if (query != null) result.query = query;
    if (sort != null) result.sort.addAll(sort);
    if (type != null) result.type = type;
    if (format != null) result.format = format;
    if (formatNot != null) result.formatNot = formatNot;
    if (formatIn != null) result.formatIn.addAll(formatIn);
    if (formatNotIn != null) result.formatNotIn.addAll(formatNotIn);
    if (status != null) result.status = status;
    if (onList != null) result.onList = onList;
    if (minAverageScore != null) result.minAverageScore = minAverageScore;
    if (maxAverageScore != null) result.maxAverageScore = maxAverageScore;
    if (averageScore != null) result.averageScore = averageScore;
    if (season != null) result.season = season;
    if (startDate != null) result.startDate = startDate;
    if (minStartDate != null) result.minStartDate = minStartDate;
    if (maxStartDate != null) result.maxStartDate = maxStartDate;
    if (episodes != null) result.episodes = episodes;
    if (minEpisodes != null) result.minEpisodes = minEpisodes;
    if (maxEpisodes != null) result.maxEpisodes = maxEpisodes;
    if (duration != null) result.duration = duration;
    if (minDuration != null) result.minDuration = minDuration;
    if (maxDuration != null) result.maxDuration = maxDuration;
    if (chapters != null) result.chapters = chapters;
    if (minChapters != null) result.minChapters = minChapters;
    if (maxChapters != null) result.maxChapters = maxChapters;
    if (volumes != null) result.volumes = volumes;
    if (minVolumes != null) result.minVolumes = minVolumes;
    if (maxVolumes != null) result.maxVolumes = maxVolumes;
    if (isAdult != null) result.isAdult = isAdult;
    if (genreIn != null) result.genreIn.addAll(genreIn);
    if (genreNotIn != null) result.genreNotIn.addAll(genreNotIn);
    if (tagIn != null) result.tagIn.addAll(tagIn);
    if (tagNotIn != null) result.tagNotIn.addAll(tagNotIn);
    if (minimumTagRank != null) result.minimumTagRank = minimumTagRank;
    return result;
  }

  FetchMediaSearchRequest._();

  factory FetchMediaSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaSearchRequest()..mergeFromBuffer(data, registry);
  factory FetchMediaSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaSearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaSearchRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..pPS(3, _omitFieldNames ? '' : 'sort')
    ..aOS(4, _omitFieldNames ? '' : 'type')
    ..aOS(5, _omitFieldNames ? '' : 'format')
    ..aOS(6, _omitFieldNames ? '' : 'formatNot')
    ..pPS(7, _omitFieldNames ? '' : 'formatIn')
    ..pPS(8, _omitFieldNames ? '' : 'formatNotIn')
    ..aOS(9, _omitFieldNames ? '' : 'status')
    ..aOB(10, _omitFieldNames ? '' : 'onList')
    ..aI(11, _omitFieldNames ? '' : 'minAverageScore')
    ..aI(12, _omitFieldNames ? '' : 'maxAverageScore')
    ..aI(13, _omitFieldNames ? '' : 'averageScore')
    ..aOS(14, _omitFieldNames ? '' : 'season')
    ..aI(15, _omitFieldNames ? '' : 'startDate')
    ..aI(16, _omitFieldNames ? '' : 'minStartDate')
    ..aI(17, _omitFieldNames ? '' : 'maxStartDate')
    ..aI(18, _omitFieldNames ? '' : 'episodes')
    ..aI(19, _omitFieldNames ? '' : 'minEpisodes')
    ..aI(20, _omitFieldNames ? '' : 'maxEpisodes')
    ..aI(21, _omitFieldNames ? '' : 'duration')
    ..aI(22, _omitFieldNames ? '' : 'minDuration')
    ..aI(23, _omitFieldNames ? '' : 'maxDuration')
    ..aI(24, _omitFieldNames ? '' : 'chapters')
    ..aI(25, _omitFieldNames ? '' : 'minChapters')
    ..aI(26, _omitFieldNames ? '' : 'maxChapters')
    ..aI(27, _omitFieldNames ? '' : 'volumes')
    ..aI(28, _omitFieldNames ? '' : 'minVolumes')
    ..aI(29, _omitFieldNames ? '' : 'maxVolumes')
    ..aOB(30, _omitFieldNames ? '' : 'isAdult')
    ..pPS(31, _omitFieldNames ? '' : 'genreIn')
    ..pPS(32, _omitFieldNames ? '' : 'genreNotIn')
    ..pPS(33, _omitFieldNames ? '' : 'tagIn')
    ..pPS(34, _omitFieldNames ? '' : 'tagNotIn')
    ..aI(35, _omitFieldNames ? '' : 'minimumTagRank')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaSearchRequest copyWith(
          void Function(FetchMediaSearchRequest) updates) =>
      super.copyWith((message) => updates(message as FetchMediaSearchRequest))
          as FetchMediaSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaSearchRequest() / FetchMediaSearchRequest.new instead')
  static FetchMediaSearchRequest create() => FetchMediaSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaSearchRequest._();
  @$core.override
  FetchMediaSearchRequest createEmptyInstance() => FetchMediaSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaSearchRequest>(
          FetchMediaSearchRequest.$_createMessage);
  static FetchMediaSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sort => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get type => $_getSZ(3);
  @$pb.TagNumber(4)
  set type($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasType() => $_has(3);
  @$pb.TagNumber(4)
  void clearType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get format => $_getSZ(4);
  @$pb.TagNumber(5)
  set format($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFormat() => $_has(4);
  @$pb.TagNumber(5)
  void clearFormat() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get formatNot => $_getSZ(5);
  @$pb.TagNumber(6)
  set formatNot($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFormatNot() => $_has(5);
  @$pb.TagNumber(6)
  void clearFormatNot() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get formatIn => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<$core.String> get formatNotIn => $_getList(7);

  @$pb.TagNumber(9)
  $core.String get status => $_getSZ(8);
  @$pb.TagNumber(9)
  set status($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearStatus() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get onList => $_getBF(9);
  @$pb.TagNumber(10)
  set onList($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasOnList() => $_has(9);
  @$pb.TagNumber(10)
  void clearOnList() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get minAverageScore => $_getIZ(10);
  @$pb.TagNumber(11)
  set minAverageScore($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasMinAverageScore() => $_has(10);
  @$pb.TagNumber(11)
  void clearMinAverageScore() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get maxAverageScore => $_getIZ(11);
  @$pb.TagNumber(12)
  set maxAverageScore($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasMaxAverageScore() => $_has(11);
  @$pb.TagNumber(12)
  void clearMaxAverageScore() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get averageScore => $_getIZ(12);
  @$pb.TagNumber(13)
  set averageScore($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAverageScore() => $_has(12);
  @$pb.TagNumber(13)
  void clearAverageScore() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get season => $_getSZ(13);
  @$pb.TagNumber(14)
  set season($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasSeason() => $_has(13);
  @$pb.TagNumber(14)
  void clearSeason() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get startDate => $_getIZ(14);
  @$pb.TagNumber(15)
  set startDate($core.int value) => $_setSignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasStartDate() => $_has(14);
  @$pb.TagNumber(15)
  void clearStartDate() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get minStartDate => $_getIZ(15);
  @$pb.TagNumber(16)
  set minStartDate($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasMinStartDate() => $_has(15);
  @$pb.TagNumber(16)
  void clearMinStartDate() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.int get maxStartDate => $_getIZ(16);
  @$pb.TagNumber(17)
  set maxStartDate($core.int value) => $_setSignedInt32(16, value);
  @$pb.TagNumber(17)
  $core.bool hasMaxStartDate() => $_has(16);
  @$pb.TagNumber(17)
  void clearMaxStartDate() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.int get episodes => $_getIZ(17);
  @$pb.TagNumber(18)
  set episodes($core.int value) => $_setSignedInt32(17, value);
  @$pb.TagNumber(18)
  $core.bool hasEpisodes() => $_has(17);
  @$pb.TagNumber(18)
  void clearEpisodes() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.int get minEpisodes => $_getIZ(18);
  @$pb.TagNumber(19)
  set minEpisodes($core.int value) => $_setSignedInt32(18, value);
  @$pb.TagNumber(19)
  $core.bool hasMinEpisodes() => $_has(18);
  @$pb.TagNumber(19)
  void clearMinEpisodes() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.int get maxEpisodes => $_getIZ(19);
  @$pb.TagNumber(20)
  set maxEpisodes($core.int value) => $_setSignedInt32(19, value);
  @$pb.TagNumber(20)
  $core.bool hasMaxEpisodes() => $_has(19);
  @$pb.TagNumber(20)
  void clearMaxEpisodes() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.int get duration => $_getIZ(20);
  @$pb.TagNumber(21)
  set duration($core.int value) => $_setSignedInt32(20, value);
  @$pb.TagNumber(21)
  $core.bool hasDuration() => $_has(20);
  @$pb.TagNumber(21)
  void clearDuration() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.int get minDuration => $_getIZ(21);
  @$pb.TagNumber(22)
  set minDuration($core.int value) => $_setSignedInt32(21, value);
  @$pb.TagNumber(22)
  $core.bool hasMinDuration() => $_has(21);
  @$pb.TagNumber(22)
  void clearMinDuration() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.int get maxDuration => $_getIZ(22);
  @$pb.TagNumber(23)
  set maxDuration($core.int value) => $_setSignedInt32(22, value);
  @$pb.TagNumber(23)
  $core.bool hasMaxDuration() => $_has(22);
  @$pb.TagNumber(23)
  void clearMaxDuration() => $_clearField(23);

  @$pb.TagNumber(24)
  $core.int get chapters => $_getIZ(23);
  @$pb.TagNumber(24)
  set chapters($core.int value) => $_setSignedInt32(23, value);
  @$pb.TagNumber(24)
  $core.bool hasChapters() => $_has(23);
  @$pb.TagNumber(24)
  void clearChapters() => $_clearField(24);

  @$pb.TagNumber(25)
  $core.int get minChapters => $_getIZ(24);
  @$pb.TagNumber(25)
  set minChapters($core.int value) => $_setSignedInt32(24, value);
  @$pb.TagNumber(25)
  $core.bool hasMinChapters() => $_has(24);
  @$pb.TagNumber(25)
  void clearMinChapters() => $_clearField(25);

  @$pb.TagNumber(26)
  $core.int get maxChapters => $_getIZ(25);
  @$pb.TagNumber(26)
  set maxChapters($core.int value) => $_setSignedInt32(25, value);
  @$pb.TagNumber(26)
  $core.bool hasMaxChapters() => $_has(25);
  @$pb.TagNumber(26)
  void clearMaxChapters() => $_clearField(26);

  @$pb.TagNumber(27)
  $core.int get volumes => $_getIZ(26);
  @$pb.TagNumber(27)
  set volumes($core.int value) => $_setSignedInt32(26, value);
  @$pb.TagNumber(27)
  $core.bool hasVolumes() => $_has(26);
  @$pb.TagNumber(27)
  void clearVolumes() => $_clearField(27);

  @$pb.TagNumber(28)
  $core.int get minVolumes => $_getIZ(27);
  @$pb.TagNumber(28)
  set minVolumes($core.int value) => $_setSignedInt32(27, value);
  @$pb.TagNumber(28)
  $core.bool hasMinVolumes() => $_has(27);
  @$pb.TagNumber(28)
  void clearMinVolumes() => $_clearField(28);

  @$pb.TagNumber(29)
  $core.int get maxVolumes => $_getIZ(28);
  @$pb.TagNumber(29)
  set maxVolumes($core.int value) => $_setSignedInt32(28, value);
  @$pb.TagNumber(29)
  $core.bool hasMaxVolumes() => $_has(28);
  @$pb.TagNumber(29)
  void clearMaxVolumes() => $_clearField(29);

  @$pb.TagNumber(30)
  $core.bool get isAdult => $_getBF(29);
  @$pb.TagNumber(30)
  set isAdult($core.bool value) => $_setBool(29, value);
  @$pb.TagNumber(30)
  $core.bool hasIsAdult() => $_has(29);
  @$pb.TagNumber(30)
  void clearIsAdult() => $_clearField(30);

  @$pb.TagNumber(31)
  $pb.PbList<$core.String> get genreIn => $_getList(30);

  @$pb.TagNumber(32)
  $pb.PbList<$core.String> get genreNotIn => $_getList(31);

  @$pb.TagNumber(33)
  $pb.PbList<$core.String> get tagIn => $_getList(32);

  @$pb.TagNumber(34)
  $pb.PbList<$core.String> get tagNotIn => $_getList(33);

  @$pb.TagNumber(35)
  $core.int get minimumTagRank => $_getIZ(34);
  @$pb.TagNumber(35)
  set minimumTagRank($core.int value) => $_setSignedInt32(34, value);
  @$pb.TagNumber(35)
  $core.bool hasMinimumTagRank() => $_has(34);
  @$pb.TagNumber(35)
  void clearMinimumTagRank() => $_clearField(35);
}

class FetchMediaSearchResponse extends $pb.GeneratedMessage {
  factory FetchMediaSearchResponse({
    $core.Iterable<$10.MediaMin>? media,
    $5.PageInfo? pageInfo,
    $core.String? error,
  }) {
    final result = FetchMediaSearchResponse._();
    if (media != null) result.media.addAll(media);
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (error != null) result.error = error;
    return result;
  }

  FetchMediaSearchResponse._();

  factory FetchMediaSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaSearchResponse()..mergeFromBuffer(data, registry);
  factory FetchMediaSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchMediaSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchMediaSearchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchMediaSearchResponse.$_createMessage)
    ..pPM<$10.MediaMin>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOM<$5.PageInfo>(2, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchMediaSearchResponse copyWith(
          void Function(FetchMediaSearchResponse) updates) =>
      super.copyWith((message) => updates(message as FetchMediaSearchResponse))
          as FetchMediaSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchMediaSearchResponse() / FetchMediaSearchResponse.new instead')
  static FetchMediaSearchResponse create() => FetchMediaSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchMediaSearchResponse._();
  @$core.override
  FetchMediaSearchResponse createEmptyInstance() =>
      FetchMediaSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchMediaSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchMediaSearchResponse>(
          FetchMediaSearchResponse.$_createMessage);
  static FetchMediaSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$10.MediaMin> get media => $_getList(0);

  @$pb.TagNumber(2)
  $5.PageInfo get pageInfo => $_getN(1);
  @$pb.TagNumber(2)
  set pageInfo($5.PageInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPageInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  $5.PageInfo ensurePageInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchStudioSearchRequest extends $pb.GeneratedMessage {
  factory FetchStudioSearchRequest({
    $core.int? page,
    $core.String? query,
    $core.Iterable<$core.String>? sort,
  }) {
    final result = FetchStudioSearchRequest._();
    if (page != null) result.page = page;
    if (query != null) result.query = query;
    if (sort != null) result.sort.addAll(sort);
    return result;
  }

  FetchStudioSearchRequest._();

  factory FetchStudioSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioSearchRequest()..mergeFromBuffer(data, registry);
  factory FetchStudioSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStudioSearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStudioSearchRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..pPS(3, _omitFieldNames ? '' : 'sort')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioSearchRequest copyWith(
          void Function(FetchStudioSearchRequest) updates) =>
      super.copyWith((message) => updates(message as FetchStudioSearchRequest))
          as FetchStudioSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStudioSearchRequest() / FetchStudioSearchRequest.new instead')
  static FetchStudioSearchRequest create() => FetchStudioSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchStudioSearchRequest._();
  @$core.override
  FetchStudioSearchRequest createEmptyInstance() =>
      FetchStudioSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchStudioSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStudioSearchRequest>(
          FetchStudioSearchRequest.$_createMessage);
  static FetchStudioSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sort => $_getList(2);
}

class FetchStudioSearchResponse extends $pb.GeneratedMessage {
  factory FetchStudioSearchResponse({
    $core.Iterable<$7.Studio>? studios,
    $5.PageInfo? pageInfo,
    $core.String? error,
  }) {
    final result = FetchStudioSearchResponse._();
    if (studios != null) result.studios.addAll(studios);
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (error != null) result.error = error;
    return result;
  }

  FetchStudioSearchResponse._();

  factory FetchStudioSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioSearchResponse()..mergeFromBuffer(data, registry);
  factory FetchStudioSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStudioSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStudioSearchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStudioSearchResponse.$_createMessage)
    ..pPM<$7.Studio>(1, _omitFieldNames ? '' : 'studios',
        subBuilder: $7.Studio.$_createMessage)
    ..aOM<$5.PageInfo>(2, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStudioSearchResponse copyWith(
          void Function(FetchStudioSearchResponse) updates) =>
      super.copyWith((message) => updates(message as FetchStudioSearchResponse))
          as FetchStudioSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStudioSearchResponse() / FetchStudioSearchResponse.new instead')
  static FetchStudioSearchResponse create() => FetchStudioSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchStudioSearchResponse._();
  @$core.override
  FetchStudioSearchResponse createEmptyInstance() =>
      FetchStudioSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchStudioSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStudioSearchResponse>(
          FetchStudioSearchResponse.$_createMessage);
  static FetchStudioSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$7.Studio> get studios => $_getList(0);

  @$pb.TagNumber(2)
  $5.PageInfo get pageInfo => $_getN(1);
  @$pb.TagNumber(2)
  set pageInfo($5.PageInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPageInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  $5.PageInfo ensurePageInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchCharacterDetailsRequest extends $pb.GeneratedMessage {
  factory FetchCharacterDetailsRequest({
    $core.int? characterId,
    $core.int? page,
  }) {
    final result = FetchCharacterDetailsRequest._();
    if (characterId != null) result.characterId = characterId;
    if (page != null) result.page = page;
    return result;
  }

  FetchCharacterDetailsRequest._();

  factory FetchCharacterDetailsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterDetailsRequest()..mergeFromBuffer(data, registry);
  factory FetchCharacterDetailsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterDetailsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchCharacterDetailsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchCharacterDetailsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'characterId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterDetailsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterDetailsRequest copyWith(
          void Function(FetchCharacterDetailsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FetchCharacterDetailsRequest))
          as FetchCharacterDetailsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchCharacterDetailsRequest() / FetchCharacterDetailsRequest.new instead')
  static FetchCharacterDetailsRequest create() =>
      FetchCharacterDetailsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchCharacterDetailsRequest._();
  @$core.override
  FetchCharacterDetailsRequest createEmptyInstance() =>
      FetchCharacterDetailsRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchCharacterDetailsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchCharacterDetailsRequest>(
          FetchCharacterDetailsRequest.$_createMessage);
  static FetchCharacterDetailsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get characterId => $_getIZ(0);
  @$pb.TagNumber(1)
  set characterId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCharacterId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCharacterId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);
}

class FetchCharacterDetailsResponse extends $pb.GeneratedMessage {
  factory FetchCharacterDetailsResponse({
    $11.Character? character,
    $core.String? error,
  }) {
    final result = FetchCharacterDetailsResponse._();
    if (character != null) result.character = character;
    if (error != null) result.error = error;
    return result;
  }

  FetchCharacterDetailsResponse._();

  factory FetchCharacterDetailsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterDetailsResponse()..mergeFromBuffer(data, registry);
  factory FetchCharacterDetailsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterDetailsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchCharacterDetailsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchCharacterDetailsResponse.$_createMessage)
    ..aOM<$11.Character>(1, _omitFieldNames ? '' : 'character',
        subBuilder: $11.Character.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterDetailsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterDetailsResponse copyWith(
          void Function(FetchCharacterDetailsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FetchCharacterDetailsResponse))
          as FetchCharacterDetailsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchCharacterDetailsResponse() / FetchCharacterDetailsResponse.new instead')
  static FetchCharacterDetailsResponse create() =>
      FetchCharacterDetailsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchCharacterDetailsResponse._();
  @$core.override
  FetchCharacterDetailsResponse createEmptyInstance() =>
      FetchCharacterDetailsResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchCharacterDetailsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchCharacterDetailsResponse>(
          FetchCharacterDetailsResponse.$_createMessage);
  static FetchCharacterDetailsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $11.Character get character => $_getN(0);
  @$pb.TagNumber(1)
  set character($11.Character value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCharacter() => $_has(0);
  @$pb.TagNumber(1)
  void clearCharacter() => $_clearField(1);
  @$pb.TagNumber(1)
  $11.Character ensureCharacter() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ToggleFavouriteCharacterRequest extends $pb.GeneratedMessage {
  factory ToggleFavouriteCharacterRequest({
    $core.int? characterId,
  }) {
    final result = ToggleFavouriteCharacterRequest._();
    if (characterId != null) result.characterId = characterId;
    return result;
  }

  ToggleFavouriteCharacterRequest._();

  factory ToggleFavouriteCharacterRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteCharacterRequest()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteCharacterRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteCharacterRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteCharacterRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteCharacterRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'characterId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteCharacterRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteCharacterRequest copyWith(
          void Function(ToggleFavouriteCharacterRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteCharacterRequest))
          as ToggleFavouriteCharacterRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteCharacterRequest() / ToggleFavouriteCharacterRequest.new instead')
  static ToggleFavouriteCharacterRequest create() =>
      ToggleFavouriteCharacterRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteCharacterRequest._();
  @$core.override
  ToggleFavouriteCharacterRequest createEmptyInstance() =>
      ToggleFavouriteCharacterRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteCharacterRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteCharacterRequest>(
          ToggleFavouriteCharacterRequest.$_createMessage);
  static ToggleFavouriteCharacterRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get characterId => $_getIZ(0);
  @$pb.TagNumber(1)
  set characterId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCharacterId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCharacterId() => $_clearField(1);
}

class ToggleFavouriteCharacterResponse extends $pb.GeneratedMessage {
  factory ToggleFavouriteCharacterResponse({
    $core.int? characterId,
    $core.String? error,
  }) {
    final result = ToggleFavouriteCharacterResponse._();
    if (characterId != null) result.characterId = characterId;
    if (error != null) result.error = error;
    return result;
  }

  ToggleFavouriteCharacterResponse._();

  factory ToggleFavouriteCharacterResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteCharacterResponse()..mergeFromBuffer(data, registry);
  factory ToggleFavouriteCharacterResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFavouriteCharacterResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFavouriteCharacterResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFavouriteCharacterResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'characterId')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteCharacterResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFavouriteCharacterResponse copyWith(
          void Function(ToggleFavouriteCharacterResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleFavouriteCharacterResponse))
          as ToggleFavouriteCharacterResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFavouriteCharacterResponse() / ToggleFavouriteCharacterResponse.new instead')
  static ToggleFavouriteCharacterResponse create() =>
      ToggleFavouriteCharacterResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleFavouriteCharacterResponse._();
  @$core.override
  ToggleFavouriteCharacterResponse createEmptyInstance() =>
      ToggleFavouriteCharacterResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleFavouriteCharacterResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFavouriteCharacterResponse>(
          ToggleFavouriteCharacterResponse.$_createMessage);
  static ToggleFavouriteCharacterResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get characterId => $_getIZ(0);
  @$pb.TagNumber(1)
  set characterId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCharacterId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCharacterId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class FetchCharacterSearchRequest extends $pb.GeneratedMessage {
  factory FetchCharacterSearchRequest({
    $core.int? page,
    $core.String? query,
    $core.Iterable<$core.String>? sort,
    $core.bool? isBirthday,
  }) {
    final result = FetchCharacterSearchRequest._();
    if (page != null) result.page = page;
    if (query != null) result.query = query;
    if (sort != null) result.sort.addAll(sort);
    if (isBirthday != null) result.isBirthday = isBirthday;
    return result;
  }

  FetchCharacterSearchRequest._();

  factory FetchCharacterSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterSearchRequest()..mergeFromBuffer(data, registry);
  factory FetchCharacterSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchCharacterSearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchCharacterSearchRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..pPS(3, _omitFieldNames ? '' : 'sort')
    ..aOB(4, _omitFieldNames ? '' : 'isBirthday')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterSearchRequest copyWith(
          void Function(FetchCharacterSearchRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FetchCharacterSearchRequest))
          as FetchCharacterSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchCharacterSearchRequest() / FetchCharacterSearchRequest.new instead')
  static FetchCharacterSearchRequest create() =>
      FetchCharacterSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchCharacterSearchRequest._();
  @$core.override
  FetchCharacterSearchRequest createEmptyInstance() =>
      FetchCharacterSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchCharacterSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchCharacterSearchRequest>(
          FetchCharacterSearchRequest.$_createMessage);
  static FetchCharacterSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sort => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get isBirthday => $_getBF(3);
  @$pb.TagNumber(4)
  set isBirthday($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsBirthday() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsBirthday() => $_clearField(4);
}

class FetchCharacterSearchResponse extends $pb.GeneratedMessage {
  factory FetchCharacterSearchResponse({
    $core.Iterable<$11.Character>? characters,
    $5.PageInfo? pageInfo,
    $core.String? error,
  }) {
    final result = FetchCharacterSearchResponse._();
    if (characters != null) result.characters.addAll(characters);
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (error != null) result.error = error;
    return result;
  }

  FetchCharacterSearchResponse._();

  factory FetchCharacterSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterSearchResponse()..mergeFromBuffer(data, registry);
  factory FetchCharacterSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchCharacterSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchCharacterSearchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchCharacterSearchResponse.$_createMessage)
    ..pPM<$11.Character>(1, _omitFieldNames ? '' : 'characters',
        subBuilder: $11.Character.$_createMessage)
    ..aOM<$5.PageInfo>(2, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchCharacterSearchResponse copyWith(
          void Function(FetchCharacterSearchResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FetchCharacterSearchResponse))
          as FetchCharacterSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchCharacterSearchResponse() / FetchCharacterSearchResponse.new instead')
  static FetchCharacterSearchResponse create() =>
      FetchCharacterSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FetchCharacterSearchResponse._();
  @$core.override
  FetchCharacterSearchResponse createEmptyInstance() =>
      FetchCharacterSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchCharacterSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchCharacterSearchResponse>(
          FetchCharacterSearchResponse.$_createMessage);
  static FetchCharacterSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$11.Character> get characters => $_getList(0);

  @$pb.TagNumber(2)
  $5.PageInfo get pageInfo => $_getN(1);
  @$pb.TagNumber(2)
  set pageInfo($5.PageInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPageInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  $5.PageInfo ensurePageInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchStaffSearchRequest extends $pb.GeneratedMessage {
  factory FetchStaffSearchRequest({
    $core.int? page,
    $core.String? query,
    $core.Iterable<$core.String>? sort,
    $core.bool? isBirthday,
  }) {
    final result = FetchStaffSearchRequest._();
    if (page != null) result.page = page;
    if (query != null) result.query = query;
    if (sort != null) result.sort.addAll(sort);
    if (isBirthday != null) result.isBirthday = isBirthday;
    return result;
  }

  FetchStaffSearchRequest._();

  factory FetchStaffSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffSearchRequest()..mergeFromBuffer(data, registry);
  factory FetchStaffSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStaffSearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStaffSearchRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..pPS(3, _omitFieldNames ? '' : 'sort')
    ..aOB(4, _omitFieldNames ? '' : 'isBirthday')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffSearchRequest copyWith(
          void Function(FetchStaffSearchRequest) updates) =>
      super.copyWith((message) => updates(message as FetchStaffSearchRequest))
          as FetchStaffSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStaffSearchRequest() / FetchStaffSearchRequest.new instead')
  static FetchStaffSearchRequest create() => FetchStaffSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchStaffSearchRequest._();
  @$core.override
  FetchStaffSearchRequest createEmptyInstance() => FetchStaffSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchStaffSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStaffSearchRequest>(
          FetchStaffSearchRequest.$_createMessage);
  static FetchStaffSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sort => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get isBirthday => $_getBF(3);
  @$pb.TagNumber(4)
  set isBirthday($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsBirthday() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsBirthday() => $_clearField(4);
}

class FetchStaffSearchResponse extends $pb.GeneratedMessage {
  factory FetchStaffSearchResponse({
    $core.Iterable<$8.Staff>? staff,
    $5.PageInfo? pageInfo,
    $core.String? error,
  }) {
    final result = FetchStaffSearchResponse._();
    if (staff != null) result.staff.addAll(staff);
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (error != null) result.error = error;
    return result;
  }

  FetchStaffSearchResponse._();

  factory FetchStaffSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffSearchResponse()..mergeFromBuffer(data, registry);
  factory FetchStaffSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchStaffSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchStaffSearchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchStaffSearchResponse.$_createMessage)
    ..pPM<$8.Staff>(1, _omitFieldNames ? '' : 'staff',
        subBuilder: $8.Staff.$_createMessage)
    ..aOM<$5.PageInfo>(2, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchStaffSearchResponse copyWith(
          void Function(FetchStaffSearchResponse) updates) =>
      super.copyWith((message) => updates(message as FetchStaffSearchResponse))
          as FetchStaffSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchStaffSearchResponse() / FetchStaffSearchResponse.new instead')
  static FetchStaffSearchResponse create() => FetchStaffSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchStaffSearchResponse._();
  @$core.override
  FetchStaffSearchResponse createEmptyInstance() =>
      FetchStaffSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchStaffSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchStaffSearchResponse>(
          FetchStaffSearchResponse.$_createMessage);
  static FetchStaffSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$8.Staff> get staff => $_getList(0);

  @$pb.TagNumber(2)
  $5.PageInfo get pageInfo => $_getN(1);
  @$pb.TagNumber(2)
  set pageInfo($5.PageInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPageInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  $5.PageInfo ensurePageInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class FetchUserSearchRequest extends $pb.GeneratedMessage {
  factory FetchUserSearchRequest({
    $core.int? page,
    $core.String? query,
    $core.Iterable<$core.String>? sort,
  }) {
    final result = FetchUserSearchRequest._();
    if (page != null) result.page = page;
    if (query != null) result.query = query;
    if (sort != null) result.sort.addAll(sort);
    return result;
  }

  FetchUserSearchRequest._();

  factory FetchUserSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchUserSearchRequest()..mergeFromBuffer(data, registry);
  factory FetchUserSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchUserSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchUserSearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchUserSearchRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..pPS(3, _omitFieldNames ? '' : 'sort')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchUserSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchUserSearchRequest copyWith(
          void Function(FetchUserSearchRequest) updates) =>
      super.copyWith((message) => updates(message as FetchUserSearchRequest))
          as FetchUserSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchUserSearchRequest() / FetchUserSearchRequest.new instead')
  static FetchUserSearchRequest create() => FetchUserSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchUserSearchRequest._();
  @$core.override
  FetchUserSearchRequest createEmptyInstance() => FetchUserSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchUserSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchUserSearchRequest>(
          FetchUserSearchRequest.$_createMessage);
  static FetchUserSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sort => $_getList(2);
}

class FetchUserSearchResponse extends $pb.GeneratedMessage {
  factory FetchUserSearchResponse({
    $core.Iterable<$12.SocialUser>? users,
    $5.PageInfo? pageInfo,
    $core.String? error,
  }) {
    final result = FetchUserSearchResponse._();
    if (users != null) result.users.addAll(users);
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (error != null) result.error = error;
    return result;
  }

  FetchUserSearchResponse._();

  factory FetchUserSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchUserSearchResponse()..mergeFromBuffer(data, registry);
  factory FetchUserSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchUserSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchUserSearchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: FetchUserSearchResponse.$_createMessage)
    ..pPM<$12.SocialUser>(1, _omitFieldNames ? '' : 'users',
        subBuilder: $12.SocialUser.$_createMessage)
    ..aOM<$5.PageInfo>(2, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchUserSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchUserSearchResponse copyWith(
          void Function(FetchUserSearchResponse) updates) =>
      super.copyWith((message) => updates(message as FetchUserSearchResponse))
          as FetchUserSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchUserSearchResponse() / FetchUserSearchResponse.new instead')
  static FetchUserSearchResponse create() => FetchUserSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchUserSearchResponse._();
  @$core.override
  FetchUserSearchResponse createEmptyInstance() => FetchUserSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchUserSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchUserSearchResponse>(
          FetchUserSearchResponse.$_createMessage);
  static FetchUserSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$12.SocialUser> get users => $_getList(0);

  @$pb.TagNumber(2)
  $5.PageInfo get pageInfo => $_getN(1);
  @$pb.TagNumber(2)
  set pageInfo($5.PageInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPageInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  $5.PageInfo ensurePageInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class UpdateCustomListsRequest extends $pb.GeneratedMessage {
  factory UpdateCustomListsRequest({
    $core.String? mediaType,
    $core.Iterable<$core.String>? customLists,
  }) {
    final result = UpdateCustomListsRequest._();
    if (mediaType != null) result.mediaType = mediaType;
    if (customLists != null) result.customLists.addAll(customLists);
    return result;
  }

  UpdateCustomListsRequest._();

  factory UpdateCustomListsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCustomListsRequest()..mergeFromBuffer(data, registry);
  factory UpdateCustomListsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCustomListsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateCustomListsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UpdateCustomListsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'mediaType')
    ..pPS(2, _omitFieldNames ? '' : 'customLists')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCustomListsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCustomListsRequest copyWith(
          void Function(UpdateCustomListsRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateCustomListsRequest))
          as UpdateCustomListsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateCustomListsRequest() / UpdateCustomListsRequest.new instead')
  static UpdateCustomListsRequest create() => UpdateCustomListsRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateCustomListsRequest._();
  @$core.override
  UpdateCustomListsRequest createEmptyInstance() =>
      UpdateCustomListsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateCustomListsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateCustomListsRequest>(
          UpdateCustomListsRequest.$_createMessage);
  static UpdateCustomListsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get mediaType => $_getSZ(0);
  @$pb.TagNumber(1)
  set mediaType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaType() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaType() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get customLists => $_getList(1);
}

class UpdateCustomListsResponse extends $pb.GeneratedMessage {
  factory UpdateCustomListsResponse({
    $core.String? error,
    $core.Iterable<$core.String>? animeCustomLists,
    $core.Iterable<$core.String>? mangaCustomLists,
  }) {
    final result = UpdateCustomListsResponse._();
    if (error != null) result.error = error;
    if (animeCustomLists != null)
      result.animeCustomLists.addAll(animeCustomLists);
    if (mangaCustomLists != null)
      result.mangaCustomLists.addAll(mangaCustomLists);
    return result;
  }

  UpdateCustomListsResponse._();

  factory UpdateCustomListsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCustomListsResponse()..mergeFromBuffer(data, registry);
  factory UpdateCustomListsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCustomListsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateCustomListsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UpdateCustomListsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'error')
    ..pPS(2, _omitFieldNames ? '' : 'animeCustomLists')
    ..pPS(3, _omitFieldNames ? '' : 'mangaCustomLists')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCustomListsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCustomListsResponse copyWith(
          void Function(UpdateCustomListsResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateCustomListsResponse))
          as UpdateCustomListsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateCustomListsResponse() / UpdateCustomListsResponse.new instead')
  static UpdateCustomListsResponse create() => UpdateCustomListsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateCustomListsResponse._();
  @$core.override
  UpdateCustomListsResponse createEmptyInstance() =>
      UpdateCustomListsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateCustomListsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateCustomListsResponse>(
          UpdateCustomListsResponse.$_createMessage);
  static UpdateCustomListsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get error => $_getSZ(0);
  @$pb.TagNumber(1)
  set error($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasError() => $_has(0);
  @$pb.TagNumber(1)
  void clearError() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get animeCustomLists => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get mangaCustomLists => $_getList(2);
}

class GetUserProfileRequest extends $pb.GeneratedMessage {
  factory GetUserProfileRequest({
    $core.int? userId,
    $core.String? username,
  }) {
    final result = GetUserProfileRequest._();
    if (userId != null) result.userId = userId;
    if (username != null) result.username = username;
    return result;
  }

  GetUserProfileRequest._();

  factory GetUserProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserProfileRequest()..mergeFromBuffer(data, registry);
  factory GetUserProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserProfileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserProfileRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileRequest copyWith(
          void Function(GetUserProfileRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserProfileRequest))
          as GetUserProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserProfileRequest() / GetUserProfileRequest.new instead')
  static GetUserProfileRequest create() => GetUserProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetUserProfileRequest._();
  @$core.override
  GetUserProfileRequest createEmptyInstance() => GetUserProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static GetUserProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserProfileRequest>(
          GetUserProfileRequest.$_createMessage);
  static GetUserProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);
}

class GetUserProfileResponse extends $pb.GeneratedMessage {
  factory GetUserProfileResponse({
    $12.UserProfile? profile,
    $core.String? error,
  }) {
    final result = GetUserProfileResponse._();
    if (profile != null) result.profile = profile;
    if (error != null) result.error = error;
    return result;
  }

  GetUserProfileResponse._();

  factory GetUserProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserProfileResponse()..mergeFromBuffer(data, registry);
  factory GetUserProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserProfileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserProfileResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserProfileResponse.$_createMessage)
    ..aOM<$12.UserProfile>(1, _omitFieldNames ? '' : 'profile',
        subBuilder: $12.UserProfile.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserProfileResponse copyWith(
          void Function(GetUserProfileResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserProfileResponse))
          as GetUserProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserProfileResponse() / GetUserProfileResponse.new instead')
  static GetUserProfileResponse create() => GetUserProfileResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetUserProfileResponse._();
  @$core.override
  GetUserProfileResponse createEmptyInstance() => GetUserProfileResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUserProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserProfileResponse>(
          GetUserProfileResponse.$_createMessage);
  static GetUserProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.UserProfile get profile => $_getN(0);
  @$pb.TagNumber(1)
  set profile($12.UserProfile value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProfile() => $_has(0);
  @$pb.TagNumber(1)
  void clearProfile() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.UserProfile ensureProfile() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ToggleFollowRequest extends $pb.GeneratedMessage {
  factory ToggleFollowRequest({
    $core.int? userId,
  }) {
    final result = ToggleFollowRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  ToggleFollowRequest._();

  factory ToggleFollowRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFollowRequest()..mergeFromBuffer(data, registry);
  factory ToggleFollowRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFollowRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFollowRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFollowRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFollowRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFollowRequest copyWith(void Function(ToggleFollowRequest) updates) =>
      super.copyWith((message) => updates(message as ToggleFollowRequest))
          as ToggleFollowRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ToggleFollowRequest() / ToggleFollowRequest.new instead')
  static ToggleFollowRequest create() => ToggleFollowRequest._();
  static $pb.GeneratedMessage $_createMessage() => ToggleFollowRequest._();
  @$core.override
  ToggleFollowRequest createEmptyInstance() => ToggleFollowRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleFollowRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFollowRequest>(
          ToggleFollowRequest.$_createMessage);
  static ToggleFollowRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class ToggleFollowResponse extends $pb.GeneratedMessage {
  factory ToggleFollowResponse({
    $core.int? userId,
    $core.bool? isFollowing,
    $core.String? error,
  }) {
    final result = ToggleFollowResponse._();
    if (userId != null) result.userId = userId;
    if (isFollowing != null) result.isFollowing = isFollowing;
    if (error != null) result.error = error;
    return result;
  }

  ToggleFollowResponse._();

  factory ToggleFollowResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFollowResponse()..mergeFromBuffer(data, registry);
  factory ToggleFollowResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleFollowResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleFollowResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleFollowResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOB(2, _omitFieldNames ? '' : 'isFollowing')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFollowResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleFollowResponse copyWith(void Function(ToggleFollowResponse) updates) =>
      super.copyWith((message) => updates(message as ToggleFollowResponse))
          as ToggleFollowResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleFollowResponse() / ToggleFollowResponse.new instead')
  static ToggleFollowResponse create() => ToggleFollowResponse._();
  static $pb.GeneratedMessage $_createMessage() => ToggleFollowResponse._();
  @$core.override
  ToggleFollowResponse createEmptyInstance() => ToggleFollowResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleFollowResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleFollowResponse>(
          ToggleFollowResponse.$_createMessage);
  static ToggleFollowResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isFollowing => $_getBF(1);
  @$pb.TagNumber(2)
  set isFollowing($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsFollowing() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsFollowing() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class GetUserActivitiesRequest extends $pb.GeneratedMessage {
  factory GetUserActivitiesRequest({
    $core.int? userId,
    $core.int? page,
    $core.int? perPage,
    $core.Iterable<$core.String>? typeIn,
  }) {
    final result = GetUserActivitiesRequest._();
    if (userId != null) result.userId = userId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    if (typeIn != null) result.typeIn.addAll(typeIn);
    return result;
  }

  GetUserActivitiesRequest._();

  factory GetUserActivitiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserActivitiesRequest()..mergeFromBuffer(data, registry);
  factory GetUserActivitiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserActivitiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserActivitiesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserActivitiesRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..pPS(4, _omitFieldNames ? '' : 'typeIn')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserActivitiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserActivitiesRequest copyWith(
          void Function(GetUserActivitiesRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserActivitiesRequest))
          as GetUserActivitiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserActivitiesRequest() / GetUserActivitiesRequest.new instead')
  static GetUserActivitiesRequest create() => GetUserActivitiesRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetUserActivitiesRequest._();
  @$core.override
  GetUserActivitiesRequest createEmptyInstance() =>
      GetUserActivitiesRequest._();
  @$core.pragma('dart2js:noInline')
  static GetUserActivitiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserActivitiesRequest>(
          GetUserActivitiesRequest.$_createMessage);
  static GetUserActivitiesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get typeIn => $_getList(3);
}

class GetUserActivitiesResponse extends $pb.GeneratedMessage {
  factory GetUserActivitiesResponse({
    $5.PageInfo? pageInfo,
    $core.Iterable<$12.UserActivity>? activities,
    $core.String? error,
  }) {
    final result = GetUserActivitiesResponse._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (activities != null) result.activities.addAll(activities);
    if (error != null) result.error = error;
    return result;
  }

  GetUserActivitiesResponse._();

  factory GetUserActivitiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserActivitiesResponse()..mergeFromBuffer(data, registry);
  factory GetUserActivitiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserActivitiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserActivitiesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserActivitiesResponse.$_createMessage)
    ..aOM<$5.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..pPM<$12.UserActivity>(2, _omitFieldNames ? '' : 'activities',
        subBuilder: $12.UserActivity.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserActivitiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserActivitiesResponse copyWith(
          void Function(GetUserActivitiesResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserActivitiesResponse))
          as GetUserActivitiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserActivitiesResponse() / GetUserActivitiesResponse.new instead')
  static GetUserActivitiesResponse create() => GetUserActivitiesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetUserActivitiesResponse._();
  @$core.override
  GetUserActivitiesResponse createEmptyInstance() =>
      GetUserActivitiesResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUserActivitiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserActivitiesResponse>(
          GetUserActivitiesResponse.$_createMessage);
  static GetUserActivitiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $5.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($5.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $5.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$12.UserActivity> get activities => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class ResolveAnilistPreviewsRequest extends $pb.GeneratedMessage {
  factory ResolveAnilistPreviewsRequest({
    $core.Iterable<$core.int>? mediaIds,
    $core.Iterable<$core.int>? characterIds,
    $core.Iterable<$core.int>? staffIds,
    $core.Iterable<$core.int>? studioIds,
    $core.Iterable<$core.int>? userIds,
    $core.Iterable<$core.String>? usernames,
  }) {
    final result = ResolveAnilistPreviewsRequest._();
    if (mediaIds != null) result.mediaIds.addAll(mediaIds);
    if (characterIds != null) result.characterIds.addAll(characterIds);
    if (staffIds != null) result.staffIds.addAll(staffIds);
    if (studioIds != null) result.studioIds.addAll(studioIds);
    if (userIds != null) result.userIds.addAll(userIds);
    if (usernames != null) result.usernames.addAll(usernames);
    return result;
  }

  ResolveAnilistPreviewsRequest._();

  factory ResolveAnilistPreviewsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveAnilistPreviewsRequest()..mergeFromBuffer(data, registry);
  factory ResolveAnilistPreviewsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveAnilistPreviewsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveAnilistPreviewsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ResolveAnilistPreviewsRequest.$_createMessage)
    ..p<$core.int>(1, _omitFieldNames ? '' : 'mediaIds', $pb.PbFieldType.K3)
    ..p<$core.int>(2, _omitFieldNames ? '' : 'characterIds', $pb.PbFieldType.K3)
    ..p<$core.int>(3, _omitFieldNames ? '' : 'staffIds', $pb.PbFieldType.K3)
    ..p<$core.int>(4, _omitFieldNames ? '' : 'studioIds', $pb.PbFieldType.K3)
    ..p<$core.int>(5, _omitFieldNames ? '' : 'userIds', $pb.PbFieldType.K3)
    ..pPS(6, _omitFieldNames ? '' : 'usernames')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveAnilistPreviewsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveAnilistPreviewsRequest copyWith(
          void Function(ResolveAnilistPreviewsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ResolveAnilistPreviewsRequest))
          as ResolveAnilistPreviewsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveAnilistPreviewsRequest() / ResolveAnilistPreviewsRequest.new instead')
  static ResolveAnilistPreviewsRequest create() =>
      ResolveAnilistPreviewsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ResolveAnilistPreviewsRequest._();
  @$core.override
  ResolveAnilistPreviewsRequest createEmptyInstance() =>
      ResolveAnilistPreviewsRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveAnilistPreviewsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveAnilistPreviewsRequest>(
          ResolveAnilistPreviewsRequest.$_createMessage);
  static ResolveAnilistPreviewsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.int> get mediaIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get characterIds => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.int> get staffIds => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.int> get studioIds => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.int> get userIds => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get usernames => $_getList(5);
}

class ResolveAnilistPreviewsResponse extends $pb.GeneratedMessage {
  factory ResolveAnilistPreviewsResponse({
    $core.Iterable<$10.MediaMin>? media,
    $core.Iterable<$11.Character>? characters,
    $core.Iterable<$8.Staff>? staff,
    $core.Iterable<$7.Studio>? studios,
    $core.Iterable<$12.UserProfile>? users,
    $core.String? error,
  }) {
    final result = ResolveAnilistPreviewsResponse._();
    if (media != null) result.media.addAll(media);
    if (characters != null) result.characters.addAll(characters);
    if (staff != null) result.staff.addAll(staff);
    if (studios != null) result.studios.addAll(studios);
    if (users != null) result.users.addAll(users);
    if (error != null) result.error = error;
    return result;
  }

  ResolveAnilistPreviewsResponse._();

  factory ResolveAnilistPreviewsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveAnilistPreviewsResponse()..mergeFromBuffer(data, registry);
  factory ResolveAnilistPreviewsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveAnilistPreviewsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveAnilistPreviewsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ResolveAnilistPreviewsResponse.$_createMessage)
    ..pPM<$10.MediaMin>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $10.MediaMin.$_createMessage)
    ..pPM<$11.Character>(2, _omitFieldNames ? '' : 'characters',
        subBuilder: $11.Character.$_createMessage)
    ..pPM<$8.Staff>(3, _omitFieldNames ? '' : 'staff',
        subBuilder: $8.Staff.$_createMessage)
    ..pPM<$7.Studio>(4, _omitFieldNames ? '' : 'studios',
        subBuilder: $7.Studio.$_createMessage)
    ..pPM<$12.UserProfile>(5, _omitFieldNames ? '' : 'users',
        subBuilder: $12.UserProfile.$_createMessage)
    ..aOS(6, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveAnilistPreviewsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveAnilistPreviewsResponse copyWith(
          void Function(ResolveAnilistPreviewsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ResolveAnilistPreviewsResponse))
          as ResolveAnilistPreviewsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveAnilistPreviewsResponse() / ResolveAnilistPreviewsResponse.new instead')
  static ResolveAnilistPreviewsResponse create() =>
      ResolveAnilistPreviewsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ResolveAnilistPreviewsResponse._();
  @$core.override
  ResolveAnilistPreviewsResponse createEmptyInstance() =>
      ResolveAnilistPreviewsResponse._();
  @$core.pragma('dart2js:noInline')
  static ResolveAnilistPreviewsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveAnilistPreviewsResponse>(
          ResolveAnilistPreviewsResponse.$_createMessage);
  static ResolveAnilistPreviewsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$10.MediaMin> get media => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$11.Character> get characters => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$8.Staff> get staff => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$7.Studio> get studios => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$12.UserProfile> get users => $_getList(4);

  @$pb.TagNumber(6)
  $core.String get error => $_getSZ(5);
  @$pb.TagNumber(6)
  set error($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasError() => $_has(5);
  @$pb.TagNumber(6)
  void clearError() => $_clearField(6);
}

class GetUserFavouritesRequest extends $pb.GeneratedMessage {
  factory GetUserFavouritesRequest({
    $core.int? userId,
    $core.String? category,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = GetUserFavouritesRequest._();
    if (userId != null) result.userId = userId;
    if (category != null) result.category = category;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  GetUserFavouritesRequest._();

  factory GetUserFavouritesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserFavouritesRequest()..mergeFromBuffer(data, registry);
  factory GetUserFavouritesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserFavouritesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserFavouritesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserFavouritesRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'category')
    ..aI(3, _omitFieldNames ? '' : 'page')
    ..aI(4, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserFavouritesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserFavouritesRequest copyWith(
          void Function(GetUserFavouritesRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserFavouritesRequest))
          as GetUserFavouritesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserFavouritesRequest() / GetUserFavouritesRequest.new instead')
  static GetUserFavouritesRequest create() => GetUserFavouritesRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetUserFavouritesRequest._();
  @$core.override
  GetUserFavouritesRequest createEmptyInstance() =>
      GetUserFavouritesRequest._();
  @$core.pragma('dart2js:noInline')
  static GetUserFavouritesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserFavouritesRequest>(
          GetUserFavouritesRequest.$_createMessage);
  static GetUserFavouritesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get category => $_getSZ(1);
  @$pb.TagNumber(2)
  set category($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCategory() => $_has(1);
  @$pb.TagNumber(2)
  void clearCategory() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get page => $_getIZ(2);
  @$pb.TagNumber(3)
  set page($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get perPage => $_getIZ(3);
  @$pb.TagNumber(4)
  set perPage($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPerPage() => $_has(3);
  @$pb.TagNumber(4)
  void clearPerPage() => $_clearField(4);
}

class GetUserFavouritesResponse extends $pb.GeneratedMessage {
  factory GetUserFavouritesResponse({
    $12.UserFavourites? favourites,
    $core.String? error,
  }) {
    final result = GetUserFavouritesResponse._();
    if (favourites != null) result.favourites = favourites;
    if (error != null) result.error = error;
    return result;
  }

  GetUserFavouritesResponse._();

  factory GetUserFavouritesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserFavouritesResponse()..mergeFromBuffer(data, registry);
  factory GetUserFavouritesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserFavouritesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserFavouritesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserFavouritesResponse.$_createMessage)
    ..aOM<$12.UserFavourites>(1, _omitFieldNames ? '' : 'favourites',
        subBuilder: $12.UserFavourites.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserFavouritesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserFavouritesResponse copyWith(
          void Function(GetUserFavouritesResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserFavouritesResponse))
          as GetUserFavouritesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserFavouritesResponse() / GetUserFavouritesResponse.new instead')
  static GetUserFavouritesResponse create() => GetUserFavouritesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetUserFavouritesResponse._();
  @$core.override
  GetUserFavouritesResponse createEmptyInstance() =>
      GetUserFavouritesResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUserFavouritesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserFavouritesResponse>(
          GetUserFavouritesResponse.$_createMessage);
  static GetUserFavouritesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.UserFavourites get favourites => $_getN(0);
  @$pb.TagNumber(1)
  set favourites($12.UserFavourites value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasFavourites() => $_has(0);
  @$pb.TagNumber(1)
  void clearFavourites() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.UserFavourites ensureFavourites() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class GetUserSocialRequest extends $pb.GeneratedMessage {
  factory GetUserSocialRequest({
    $core.int? userId,
    $core.bool? isFollowers,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = GetUserSocialRequest._();
    if (userId != null) result.userId = userId;
    if (isFollowers != null) result.isFollowers = isFollowers;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  GetUserSocialRequest._();

  factory GetUserSocialRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserSocialRequest()..mergeFromBuffer(data, registry);
  factory GetUserSocialRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserSocialRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserSocialRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserSocialRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOB(2, _omitFieldNames ? '' : 'isFollowers')
    ..aI(3, _omitFieldNames ? '' : 'page')
    ..aI(4, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserSocialRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserSocialRequest copyWith(void Function(GetUserSocialRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserSocialRequest))
          as GetUserSocialRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserSocialRequest() / GetUserSocialRequest.new instead')
  static GetUserSocialRequest create() => GetUserSocialRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetUserSocialRequest._();
  @$core.override
  GetUserSocialRequest createEmptyInstance() => GetUserSocialRequest._();
  @$core.pragma('dart2js:noInline')
  static GetUserSocialRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserSocialRequest>(
          GetUserSocialRequest.$_createMessage);
  static GetUserSocialRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isFollowers => $_getBF(1);
  @$pb.TagNumber(2)
  set isFollowers($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsFollowers() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsFollowers() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get page => $_getIZ(2);
  @$pb.TagNumber(3)
  set page($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get perPage => $_getIZ(3);
  @$pb.TagNumber(4)
  set perPage($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPerPage() => $_has(3);
  @$pb.TagNumber(4)
  void clearPerPage() => $_clearField(4);
}

class GetUserSocialResponse extends $pb.GeneratedMessage {
  factory GetUserSocialResponse({
    $5.PageInfo? pageInfo,
    $core.int? total,
    $core.Iterable<$12.SocialUser>? users,
    $core.String? error,
  }) {
    final result = GetUserSocialResponse._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (total != null) result.total = total;
    if (users != null) result.users.addAll(users);
    if (error != null) result.error = error;
    return result;
  }

  GetUserSocialResponse._();

  factory GetUserSocialResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserSocialResponse()..mergeFromBuffer(data, registry);
  factory GetUserSocialResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserSocialResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserSocialResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserSocialResponse.$_createMessage)
    ..aOM<$5.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<$12.SocialUser>(3, _omitFieldNames ? '' : 'users',
        subBuilder: $12.SocialUser.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserSocialResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserSocialResponse copyWith(
          void Function(GetUserSocialResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserSocialResponse))
          as GetUserSocialResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserSocialResponse() / GetUserSocialResponse.new instead')
  static GetUserSocialResponse create() => GetUserSocialResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetUserSocialResponse._();
  @$core.override
  GetUserSocialResponse createEmptyInstance() => GetUserSocialResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUserSocialResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserSocialResponse>(
          GetUserSocialResponse.$_createMessage);
  static GetUserSocialResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $5.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($5.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $5.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$12.SocialUser> get users => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get error => $_getSZ(3);
  @$pb.TagNumber(4)
  set error($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasError() => $_has(3);
  @$pb.TagNumber(4)
  void clearError() => $_clearField(4);
}

class GetUserStatisticsRequest extends $pb.GeneratedMessage {
  factory GetUserStatisticsRequest({
    $core.int? userId,
  }) {
    final result = GetUserStatisticsRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  GetUserStatisticsRequest._();

  factory GetUserStatisticsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserStatisticsRequest()..mergeFromBuffer(data, registry);
  factory GetUserStatisticsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserStatisticsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserStatisticsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserStatisticsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserStatisticsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserStatisticsRequest copyWith(
          void Function(GetUserStatisticsRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserStatisticsRequest))
          as GetUserStatisticsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserStatisticsRequest() / GetUserStatisticsRequest.new instead')
  static GetUserStatisticsRequest create() => GetUserStatisticsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetUserStatisticsRequest._();
  @$core.override
  GetUserStatisticsRequest createEmptyInstance() =>
      GetUserStatisticsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetUserStatisticsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserStatisticsRequest>(
          GetUserStatisticsRequest.$_createMessage);
  static GetUserStatisticsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class GetUserStatisticsResponse extends $pb.GeneratedMessage {
  factory GetUserStatisticsResponse({
    $12.UserStatistics? statistics,
    $core.String? error,
  }) {
    final result = GetUserStatisticsResponse._();
    if (statistics != null) result.statistics = statistics;
    if (error != null) result.error = error;
    return result;
  }

  GetUserStatisticsResponse._();

  factory GetUserStatisticsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserStatisticsResponse()..mergeFromBuffer(data, registry);
  factory GetUserStatisticsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserStatisticsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserStatisticsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUserStatisticsResponse.$_createMessage)
    ..aOM<$12.UserStatistics>(1, _omitFieldNames ? '' : 'statistics',
        subBuilder: $12.UserStatistics.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserStatisticsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserStatisticsResponse copyWith(
          void Function(GetUserStatisticsResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserStatisticsResponse))
          as GetUserStatisticsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUserStatisticsResponse() / GetUserStatisticsResponse.new instead')
  static GetUserStatisticsResponse create() => GetUserStatisticsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetUserStatisticsResponse._();
  @$core.override
  GetUserStatisticsResponse createEmptyInstance() =>
      GetUserStatisticsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUserStatisticsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserStatisticsResponse>(
          GetUserStatisticsResponse.$_createMessage);
  static GetUserStatisticsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.UserStatistics get statistics => $_getN(0);
  @$pb.TagNumber(1)
  set statistics($12.UserStatistics value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatistics() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatistics() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.UserStatistics ensureStatistics() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class GetActivityByIdRequest extends $pb.GeneratedMessage {
  factory GetActivityByIdRequest({
    $core.int? activityId,
  }) {
    final result = GetActivityByIdRequest._();
    if (activityId != null) result.activityId = activityId;
    return result;
  }

  GetActivityByIdRequest._();

  factory GetActivityByIdRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityByIdRequest()..mergeFromBuffer(data, registry);
  factory GetActivityByIdRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityByIdRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetActivityByIdRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetActivityByIdRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'activityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityByIdRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityByIdRequest copyWith(
          void Function(GetActivityByIdRequest) updates) =>
      super.copyWith((message) => updates(message as GetActivityByIdRequest))
          as GetActivityByIdRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetActivityByIdRequest() / GetActivityByIdRequest.new instead')
  static GetActivityByIdRequest create() => GetActivityByIdRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetActivityByIdRequest._();
  @$core.override
  GetActivityByIdRequest createEmptyInstance() => GetActivityByIdRequest._();
  @$core.pragma('dart2js:noInline')
  static GetActivityByIdRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetActivityByIdRequest>(
          GetActivityByIdRequest.$_createMessage);
  static GetActivityByIdRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get activityId => $_getIZ(0);
  @$pb.TagNumber(1)
  set activityId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActivityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivityId() => $_clearField(1);
}

class GetActivityByIdResponse extends $pb.GeneratedMessage {
  factory GetActivityByIdResponse({
    $12.UserActivity? activity,
    $core.String? error,
  }) {
    final result = GetActivityByIdResponse._();
    if (activity != null) result.activity = activity;
    if (error != null) result.error = error;
    return result;
  }

  GetActivityByIdResponse._();

  factory GetActivityByIdResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityByIdResponse()..mergeFromBuffer(data, registry);
  factory GetActivityByIdResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityByIdResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetActivityByIdResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetActivityByIdResponse.$_createMessage)
    ..aOM<$12.UserActivity>(1, _omitFieldNames ? '' : 'activity',
        subBuilder: $12.UserActivity.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityByIdResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityByIdResponse copyWith(
          void Function(GetActivityByIdResponse) updates) =>
      super.copyWith((message) => updates(message as GetActivityByIdResponse))
          as GetActivityByIdResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetActivityByIdResponse() / GetActivityByIdResponse.new instead')
  static GetActivityByIdResponse create() => GetActivityByIdResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetActivityByIdResponse._();
  @$core.override
  GetActivityByIdResponse createEmptyInstance() => GetActivityByIdResponse._();
  @$core.pragma('dart2js:noInline')
  static GetActivityByIdResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetActivityByIdResponse>(
          GetActivityByIdResponse.$_createMessage);
  static GetActivityByIdResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.UserActivity get activity => $_getN(0);
  @$pb.TagNumber(1)
  set activity($12.UserActivity value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasActivity() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivity() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.UserActivity ensureActivity() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class GetActivityRepliesRequest extends $pb.GeneratedMessage {
  factory GetActivityRepliesRequest({
    $core.int? activityId,
    $core.int? page,
    $core.int? perPage,
  }) {
    final result = GetActivityRepliesRequest._();
    if (activityId != null) result.activityId = activityId;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    return result;
  }

  GetActivityRepliesRequest._();

  factory GetActivityRepliesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityRepliesRequest()..mergeFromBuffer(data, registry);
  factory GetActivityRepliesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityRepliesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetActivityRepliesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetActivityRepliesRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'activityId')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityRepliesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityRepliesRequest copyWith(
          void Function(GetActivityRepliesRequest) updates) =>
      super.copyWith((message) => updates(message as GetActivityRepliesRequest))
          as GetActivityRepliesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetActivityRepliesRequest() / GetActivityRepliesRequest.new instead')
  static GetActivityRepliesRequest create() => GetActivityRepliesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetActivityRepliesRequest._();
  @$core.override
  GetActivityRepliesRequest createEmptyInstance() =>
      GetActivityRepliesRequest._();
  @$core.pragma('dart2js:noInline')
  static GetActivityRepliesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetActivityRepliesRequest>(
          GetActivityRepliesRequest.$_createMessage);
  static GetActivityRepliesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get activityId => $_getIZ(0);
  @$pb.TagNumber(1)
  set activityId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActivityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);
}

class GetActivityRepliesResponse extends $pb.GeneratedMessage {
  factory GetActivityRepliesResponse({
    $5.PageInfo? pageInfo,
    $core.int? total,
    $core.Iterable<$12.ActivityReply>? replies,
    $core.String? error,
  }) {
    final result = GetActivityRepliesResponse._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (total != null) result.total = total;
    if (replies != null) result.replies.addAll(replies);
    if (error != null) result.error = error;
    return result;
  }

  GetActivityRepliesResponse._();

  factory GetActivityRepliesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityRepliesResponse()..mergeFromBuffer(data, registry);
  factory GetActivityRepliesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityRepliesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetActivityRepliesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetActivityRepliesResponse.$_createMessage)
    ..aOM<$5.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<$12.ActivityReply>(3, _omitFieldNames ? '' : 'replies',
        subBuilder: $12.ActivityReply.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityRepliesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityRepliesResponse copyWith(
          void Function(GetActivityRepliesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetActivityRepliesResponse))
          as GetActivityRepliesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetActivityRepliesResponse() / GetActivityRepliesResponse.new instead')
  static GetActivityRepliesResponse create() => GetActivityRepliesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetActivityRepliesResponse._();
  @$core.override
  GetActivityRepliesResponse createEmptyInstance() =>
      GetActivityRepliesResponse._();
  @$core.pragma('dart2js:noInline')
  static GetActivityRepliesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetActivityRepliesResponse>(
          GetActivityRepliesResponse.$_createMessage);
  static GetActivityRepliesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $5.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($5.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $5.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$12.ActivityReply> get replies => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get error => $_getSZ(3);
  @$pb.TagNumber(4)
  set error($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasError() => $_has(3);
  @$pb.TagNumber(4)
  void clearError() => $_clearField(4);
}

class SaveActivityReplyRequest extends $pb.GeneratedMessage {
  factory SaveActivityReplyRequest({
    $core.int? activityId,
    $core.String? text,
    $core.int? replyId,
  }) {
    final result = SaveActivityReplyRequest._();
    if (activityId != null) result.activityId = activityId;
    if (text != null) result.text = text;
    if (replyId != null) result.replyId = replyId;
    return result;
  }

  SaveActivityReplyRequest._();

  factory SaveActivityReplyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveActivityReplyRequest()..mergeFromBuffer(data, registry);
  factory SaveActivityReplyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveActivityReplyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveActivityReplyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveActivityReplyRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'activityId')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..aI(3, _omitFieldNames ? '' : 'replyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveActivityReplyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveActivityReplyRequest copyWith(
          void Function(SaveActivityReplyRequest) updates) =>
      super.copyWith((message) => updates(message as SaveActivityReplyRequest))
          as SaveActivityReplyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveActivityReplyRequest() / SaveActivityReplyRequest.new instead')
  static SaveActivityReplyRequest create() => SaveActivityReplyRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveActivityReplyRequest._();
  @$core.override
  SaveActivityReplyRequest createEmptyInstance() =>
      SaveActivityReplyRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveActivityReplyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveActivityReplyRequest>(
          SaveActivityReplyRequest.$_createMessage);
  static SaveActivityReplyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get activityId => $_getIZ(0);
  @$pb.TagNumber(1)
  set activityId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActivityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get replyId => $_getIZ(2);
  @$pb.TagNumber(3)
  set replyId($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReplyId() => $_has(2);
  @$pb.TagNumber(3)
  void clearReplyId() => $_clearField(3);
}

class SaveActivityReplyResponse extends $pb.GeneratedMessage {
  factory SaveActivityReplyResponse({
    $12.ActivityReply? reply,
    $core.String? error,
  }) {
    final result = SaveActivityReplyResponse._();
    if (reply != null) result.reply = reply;
    if (error != null) result.error = error;
    return result;
  }

  SaveActivityReplyResponse._();

  factory SaveActivityReplyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveActivityReplyResponse()..mergeFromBuffer(data, registry);
  factory SaveActivityReplyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveActivityReplyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveActivityReplyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveActivityReplyResponse.$_createMessage)
    ..aOM<$12.ActivityReply>(1, _omitFieldNames ? '' : 'reply',
        subBuilder: $12.ActivityReply.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveActivityReplyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveActivityReplyResponse copyWith(
          void Function(SaveActivityReplyResponse) updates) =>
      super.copyWith((message) => updates(message as SaveActivityReplyResponse))
          as SaveActivityReplyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveActivityReplyResponse() / SaveActivityReplyResponse.new instead')
  static SaveActivityReplyResponse create() => SaveActivityReplyResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveActivityReplyResponse._();
  @$core.override
  SaveActivityReplyResponse createEmptyInstance() =>
      SaveActivityReplyResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveActivityReplyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveActivityReplyResponse>(
          SaveActivityReplyResponse.$_createMessage);
  static SaveActivityReplyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.ActivityReply get reply => $_getN(0);
  @$pb.TagNumber(1)
  set reply($12.ActivityReply value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReply() => $_has(0);
  @$pb.TagNumber(1)
  void clearReply() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.ActivityReply ensureReply() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ToggleActivityReplyLikeRequest extends $pb.GeneratedMessage {
  factory ToggleActivityReplyLikeRequest({
    $core.int? replyId,
  }) {
    final result = ToggleActivityReplyLikeRequest._();
    if (replyId != null) result.replyId = replyId;
    return result;
  }

  ToggleActivityReplyLikeRequest._();

  factory ToggleActivityReplyLikeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityReplyLikeRequest()..mergeFromBuffer(data, registry);
  factory ToggleActivityReplyLikeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityReplyLikeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleActivityReplyLikeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleActivityReplyLikeRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'replyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityReplyLikeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityReplyLikeRequest copyWith(
          void Function(ToggleActivityReplyLikeRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleActivityReplyLikeRequest))
          as ToggleActivityReplyLikeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleActivityReplyLikeRequest() / ToggleActivityReplyLikeRequest.new instead')
  static ToggleActivityReplyLikeRequest create() =>
      ToggleActivityReplyLikeRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleActivityReplyLikeRequest._();
  @$core.override
  ToggleActivityReplyLikeRequest createEmptyInstance() =>
      ToggleActivityReplyLikeRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleActivityReplyLikeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleActivityReplyLikeRequest>(
          ToggleActivityReplyLikeRequest.$_createMessage);
  static ToggleActivityReplyLikeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get replyId => $_getIZ(0);
  @$pb.TagNumber(1)
  set replyId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReplyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearReplyId() => $_clearField(1);
}

class ToggleActivityReplyLikeResponse extends $pb.GeneratedMessage {
  factory ToggleActivityReplyLikeResponse({
    $core.int? replyId,
    $core.Iterable<$core.int>? likedUserIds,
    $core.String? error,
  }) {
    final result = ToggleActivityReplyLikeResponse._();
    if (replyId != null) result.replyId = replyId;
    if (likedUserIds != null) result.likedUserIds.addAll(likedUserIds);
    if (error != null) result.error = error;
    return result;
  }

  ToggleActivityReplyLikeResponse._();

  factory ToggleActivityReplyLikeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityReplyLikeResponse()..mergeFromBuffer(data, registry);
  factory ToggleActivityReplyLikeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleActivityReplyLikeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleActivityReplyLikeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: ToggleActivityReplyLikeResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'replyId')
    ..p<$core.int>(2, _omitFieldNames ? '' : 'likedUserIds', $pb.PbFieldType.K3)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityReplyLikeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleActivityReplyLikeResponse copyWith(
          void Function(ToggleActivityReplyLikeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ToggleActivityReplyLikeResponse))
          as ToggleActivityReplyLikeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleActivityReplyLikeResponse() / ToggleActivityReplyLikeResponse.new instead')
  static ToggleActivityReplyLikeResponse create() =>
      ToggleActivityReplyLikeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ToggleActivityReplyLikeResponse._();
  @$core.override
  ToggleActivityReplyLikeResponse createEmptyInstance() =>
      ToggleActivityReplyLikeResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleActivityReplyLikeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleActivityReplyLikeResponse>(
          ToggleActivityReplyLikeResponse.$_createMessage);
  static ToggleActivityReplyLikeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get replyId => $_getIZ(0);
  @$pb.TagNumber(1)
  set replyId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReplyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearReplyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get likedUserIds => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class SaveTextActivityRequest extends $pb.GeneratedMessage {
  factory SaveTextActivityRequest({
    $core.int? id,
    $core.String? text,
  }) {
    final result = SaveTextActivityRequest._();
    if (id != null) result.id = id;
    if (text != null) result.text = text;
    return result;
  }

  SaveTextActivityRequest._();

  factory SaveTextActivityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTextActivityRequest()..mergeFromBuffer(data, registry);
  factory SaveTextActivityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTextActivityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveTextActivityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveTextActivityRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTextActivityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTextActivityRequest copyWith(
          void Function(SaveTextActivityRequest) updates) =>
      super.copyWith((message) => updates(message as SaveTextActivityRequest))
          as SaveTextActivityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveTextActivityRequest() / SaveTextActivityRequest.new instead')
  static SaveTextActivityRequest create() => SaveTextActivityRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveTextActivityRequest._();
  @$core.override
  SaveTextActivityRequest createEmptyInstance() => SaveTextActivityRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveTextActivityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveTextActivityRequest>(
          SaveTextActivityRequest.$_createMessage);
  static SaveTextActivityRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);
}

class SaveTextActivityResponse extends $pb.GeneratedMessage {
  factory SaveTextActivityResponse({
    $12.UserActivity? activity,
    $core.String? error,
  }) {
    final result = SaveTextActivityResponse._();
    if (activity != null) result.activity = activity;
    if (error != null) result.error = error;
    return result;
  }

  SaveTextActivityResponse._();

  factory SaveTextActivityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTextActivityResponse()..mergeFromBuffer(data, registry);
  factory SaveTextActivityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTextActivityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveTextActivityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveTextActivityResponse.$_createMessage)
    ..aOM<$12.UserActivity>(1, _omitFieldNames ? '' : 'activity',
        subBuilder: $12.UserActivity.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTextActivityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTextActivityResponse copyWith(
          void Function(SaveTextActivityResponse) updates) =>
      super.copyWith((message) => updates(message as SaveTextActivityResponse))
          as SaveTextActivityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveTextActivityResponse() / SaveTextActivityResponse.new instead')
  static SaveTextActivityResponse create() => SaveTextActivityResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveTextActivityResponse._();
  @$core.override
  SaveTextActivityResponse createEmptyInstance() =>
      SaveTextActivityResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveTextActivityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveTextActivityResponse>(
          SaveTextActivityResponse.$_createMessage);
  static SaveTextActivityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.UserActivity get activity => $_getN(0);
  @$pb.TagNumber(1)
  set activity($12.UserActivity value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasActivity() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivity() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.UserActivity ensureActivity() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class SaveMessageActivityRequest extends $pb.GeneratedMessage {
  factory SaveMessageActivityRequest({
    $core.int? id,
    $core.int? recipientId,
    $core.String? message,
    $core.bool? isPrivate,
  }) {
    final result = SaveMessageActivityRequest._();
    if (id != null) result.id = id;
    if (recipientId != null) result.recipientId = recipientId;
    if (message != null) result.message = message;
    if (isPrivate != null) result.isPrivate = isPrivate;
    return result;
  }

  SaveMessageActivityRequest._();

  factory SaveMessageActivityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMessageActivityRequest()..mergeFromBuffer(data, registry);
  factory SaveMessageActivityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMessageActivityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveMessageActivityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveMessageActivityRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'recipientId')
    ..aOS(3, _omitFieldNames ? '' : 'message')
    ..aOB(4, _omitFieldNames ? '' : 'isPrivate')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMessageActivityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMessageActivityRequest copyWith(
          void Function(SaveMessageActivityRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SaveMessageActivityRequest))
          as SaveMessageActivityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveMessageActivityRequest() / SaveMessageActivityRequest.new instead')
  static SaveMessageActivityRequest create() => SaveMessageActivityRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveMessageActivityRequest._();
  @$core.override
  SaveMessageActivityRequest createEmptyInstance() =>
      SaveMessageActivityRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveMessageActivityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveMessageActivityRequest>(
          SaveMessageActivityRequest.$_createMessage);
  static SaveMessageActivityRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get recipientId => $_getIZ(1);
  @$pb.TagNumber(2)
  set recipientId($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecipientId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipientId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get message => $_getSZ(2);
  @$pb.TagNumber(3)
  set message($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMessage() => $_has(2);
  @$pb.TagNumber(3)
  void clearMessage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isPrivate => $_getBF(3);
  @$pb.TagNumber(4)
  set isPrivate($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsPrivate() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsPrivate() => $_clearField(4);
}

class SaveMessageActivityResponse extends $pb.GeneratedMessage {
  factory SaveMessageActivityResponse({
    $12.UserActivity? activity,
    $core.String? error,
  }) {
    final result = SaveMessageActivityResponse._();
    if (activity != null) result.activity = activity;
    if (error != null) result.error = error;
    return result;
  }

  SaveMessageActivityResponse._();

  factory SaveMessageActivityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMessageActivityResponse()..mergeFromBuffer(data, registry);
  factory SaveMessageActivityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveMessageActivityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveMessageActivityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: SaveMessageActivityResponse.$_createMessage)
    ..aOM<$12.UserActivity>(1, _omitFieldNames ? '' : 'activity',
        subBuilder: $12.UserActivity.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMessageActivityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveMessageActivityResponse copyWith(
          void Function(SaveMessageActivityResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SaveMessageActivityResponse))
          as SaveMessageActivityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveMessageActivityResponse() / SaveMessageActivityResponse.new instead')
  static SaveMessageActivityResponse create() =>
      SaveMessageActivityResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveMessageActivityResponse._();
  @$core.override
  SaveMessageActivityResponse createEmptyInstance() =>
      SaveMessageActivityResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveMessageActivityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveMessageActivityResponse>(
          SaveMessageActivityResponse.$_createMessage);
  static SaveMessageActivityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $12.UserActivity get activity => $_getN(0);
  @$pb.TagNumber(1)
  set activity($12.UserActivity value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasActivity() => $_has(0);
  @$pb.TagNumber(1)
  void clearActivity() => $_clearField(1);
  @$pb.TagNumber(1)
  $12.UserActivity ensureActivity() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class DeleteActivityRequest extends $pb.GeneratedMessage {
  factory DeleteActivityRequest({
    $core.int? id,
  }) {
    final result = DeleteActivityRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteActivityRequest._();

  factory DeleteActivityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityRequest()..mergeFromBuffer(data, registry);
  factory DeleteActivityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteActivityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: DeleteActivityRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityRequest copyWith(
          void Function(DeleteActivityRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteActivityRequest))
          as DeleteActivityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteActivityRequest() / DeleteActivityRequest.new instead')
  static DeleteActivityRequest create() => DeleteActivityRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteActivityRequest._();
  @$core.override
  DeleteActivityRequest createEmptyInstance() => DeleteActivityRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteActivityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteActivityRequest>(
          DeleteActivityRequest.$_createMessage);
  static DeleteActivityRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteActivityResponse extends $pb.GeneratedMessage {
  factory DeleteActivityResponse({
    $core.bool? deleted,
    $core.String? error,
  }) {
    final result = DeleteActivityResponse._();
    if (deleted != null) result.deleted = deleted;
    if (error != null) result.error = error;
    return result;
  }

  DeleteActivityResponse._();

  factory DeleteActivityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityResponse()..mergeFromBuffer(data, registry);
  factory DeleteActivityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteActivityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: DeleteActivityResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'deleted')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityResponse copyWith(
          void Function(DeleteActivityResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteActivityResponse))
          as DeleteActivityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteActivityResponse() / DeleteActivityResponse.new instead')
  static DeleteActivityResponse create() => DeleteActivityResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteActivityResponse._();
  @$core.override
  DeleteActivityResponse createEmptyInstance() => DeleteActivityResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteActivityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteActivityResponse>(
          DeleteActivityResponse.$_createMessage);
  static DeleteActivityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get deleted => $_getBF(0);
  @$pb.TagNumber(1)
  set deleted($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeleted() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeleted() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class DeleteActivityReplyRequest extends $pb.GeneratedMessage {
  factory DeleteActivityReplyRequest({
    $core.int? id,
  }) {
    final result = DeleteActivityReplyRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteActivityReplyRequest._();

  factory DeleteActivityReplyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityReplyRequest()..mergeFromBuffer(data, registry);
  factory DeleteActivityReplyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityReplyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteActivityReplyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: DeleteActivityReplyRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityReplyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityReplyRequest copyWith(
          void Function(DeleteActivityReplyRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteActivityReplyRequest))
          as DeleteActivityReplyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteActivityReplyRequest() / DeleteActivityReplyRequest.new instead')
  static DeleteActivityReplyRequest create() => DeleteActivityReplyRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteActivityReplyRequest._();
  @$core.override
  DeleteActivityReplyRequest createEmptyInstance() =>
      DeleteActivityReplyRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteActivityReplyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteActivityReplyRequest>(
          DeleteActivityReplyRequest.$_createMessage);
  static DeleteActivityReplyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteActivityReplyResponse extends $pb.GeneratedMessage {
  factory DeleteActivityReplyResponse({
    $core.bool? deleted,
    $core.String? error,
  }) {
    final result = DeleteActivityReplyResponse._();
    if (deleted != null) result.deleted = deleted;
    if (error != null) result.error = error;
    return result;
  }

  DeleteActivityReplyResponse._();

  factory DeleteActivityReplyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityReplyResponse()..mergeFromBuffer(data, registry);
  factory DeleteActivityReplyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteActivityReplyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteActivityReplyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: DeleteActivityReplyResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'deleted')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityReplyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteActivityReplyResponse copyWith(
          void Function(DeleteActivityReplyResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteActivityReplyResponse))
          as DeleteActivityReplyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteActivityReplyResponse() / DeleteActivityReplyResponse.new instead')
  static DeleteActivityReplyResponse create() =>
      DeleteActivityReplyResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteActivityReplyResponse._();
  @$core.override
  DeleteActivityReplyResponse createEmptyInstance() =>
      DeleteActivityReplyResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteActivityReplyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteActivityReplyResponse>(
          DeleteActivityReplyResponse.$_createMessage);
  static DeleteActivityReplyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get deleted => $_getBF(0);
  @$pb.TagNumber(1)
  set deleted($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeleted() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeleted() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class AiringScheduleItem extends $pb.GeneratedMessage {
  factory AiringScheduleItem({
    $core.int? id,
    $core.int? airingAt,
    $core.int? timeUntilAiring,
    $core.int? episode,
    $10.MediaMin? media,
    $core.bool? onUserList,
    $core.String? userListStatus,
  }) {
    final result = AiringScheduleItem._();
    if (id != null) result.id = id;
    if (airingAt != null) result.airingAt = airingAt;
    if (timeUntilAiring != null) result.timeUntilAiring = timeUntilAiring;
    if (episode != null) result.episode = episode;
    if (media != null) result.media = media;
    if (onUserList != null) result.onUserList = onUserList;
    if (userListStatus != null) result.userListStatus = userListStatus;
    return result;
  }

  AiringScheduleItem._();

  factory AiringScheduleItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AiringScheduleItem()..mergeFromBuffer(data, registry);
  factory AiringScheduleItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AiringScheduleItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AiringScheduleItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: AiringScheduleItem.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'airingAt')
    ..aI(3, _omitFieldNames ? '' : 'timeUntilAiring')
    ..aI(4, _omitFieldNames ? '' : 'episode')
    ..aOM<$10.MediaMin>(5, _omitFieldNames ? '' : 'media',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOB(6, _omitFieldNames ? '' : 'onUserList')
    ..aOS(7, _omitFieldNames ? '' : 'userListStatus')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AiringScheduleItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AiringScheduleItem copyWith(void Function(AiringScheduleItem) updates) =>
      super.copyWith((message) => updates(message as AiringScheduleItem))
          as AiringScheduleItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AiringScheduleItem() / AiringScheduleItem.new instead')
  static AiringScheduleItem create() => AiringScheduleItem._();
  static $pb.GeneratedMessage $_createMessage() => AiringScheduleItem._();
  @$core.override
  AiringScheduleItem createEmptyInstance() => AiringScheduleItem._();
  @$core.pragma('dart2js:noInline')
  static AiringScheduleItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AiringScheduleItem>(
          AiringScheduleItem.$_createMessage);
  static AiringScheduleItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get airingAt => $_getIZ(1);
  @$pb.TagNumber(2)
  set airingAt($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAiringAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearAiringAt() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get timeUntilAiring => $_getIZ(2);
  @$pb.TagNumber(3)
  set timeUntilAiring($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTimeUntilAiring() => $_has(2);
  @$pb.TagNumber(3)
  void clearTimeUntilAiring() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get episode => $_getIZ(3);
  @$pb.TagNumber(4)
  set episode($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEpisode() => $_has(3);
  @$pb.TagNumber(4)
  void clearEpisode() => $_clearField(4);

  @$pb.TagNumber(5)
  $10.MediaMin get media => $_getN(4);
  @$pb.TagNumber(5)
  set media($10.MediaMin value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasMedia() => $_has(4);
  @$pb.TagNumber(5)
  void clearMedia() => $_clearField(5);
  @$pb.TagNumber(5)
  $10.MediaMin ensureMedia() => $_ensure(4);

  @$pb.TagNumber(6)
  $core.bool get onUserList => $_getBF(5);
  @$pb.TagNumber(6)
  set onUserList($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOnUserList() => $_has(5);
  @$pb.TagNumber(6)
  void clearOnUserList() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get userListStatus => $_getSZ(6);
  @$pb.TagNumber(7)
  set userListStatus($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUserListStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearUserListStatus() => $_clearField(7);
}

class GetHomeDiscoveryRequest extends $pb.GeneratedMessage {
  factory GetHomeDiscoveryRequest({
    $core.int? airingAtGreater,
    $core.String? nextSeason,
    $core.int? nextSeasonYear,
    $core.bool? isAdult,
    $core.int? storiesMinCreatedAt,
    $core.Iterable<$core.int>? airingMediaIds,
    $core.int? airingAtLesser,
    $core.String? currentSeason,
    $core.int? currentSeasonYear,
    $core.int? mangaStartDateGreater,
    $core.int? mangaStartDateLesser,
    $core.int? mangaEndDateGreater,
    $core.int? viewerId,
    $core.Iterable<$core.String>? sections,
  }) {
    final result = GetHomeDiscoveryRequest._();
    if (airingAtGreater != null) result.airingAtGreater = airingAtGreater;
    if (nextSeason != null) result.nextSeason = nextSeason;
    if (nextSeasonYear != null) result.nextSeasonYear = nextSeasonYear;
    if (isAdult != null) result.isAdult = isAdult;
    if (storiesMinCreatedAt != null)
      result.storiesMinCreatedAt = storiesMinCreatedAt;
    if (airingMediaIds != null) result.airingMediaIds.addAll(airingMediaIds);
    if (airingAtLesser != null) result.airingAtLesser = airingAtLesser;
    if (currentSeason != null) result.currentSeason = currentSeason;
    if (currentSeasonYear != null) result.currentSeasonYear = currentSeasonYear;
    if (mangaStartDateGreater != null)
      result.mangaStartDateGreater = mangaStartDateGreater;
    if (mangaStartDateLesser != null)
      result.mangaStartDateLesser = mangaStartDateLesser;
    if (mangaEndDateGreater != null)
      result.mangaEndDateGreater = mangaEndDateGreater;
    if (viewerId != null) result.viewerId = viewerId;
    if (sections != null) result.sections.addAll(sections);
    return result;
  }

  GetHomeDiscoveryRequest._();

  factory GetHomeDiscoveryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetHomeDiscoveryRequest()..mergeFromBuffer(data, registry);
  factory GetHomeDiscoveryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetHomeDiscoveryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetHomeDiscoveryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetHomeDiscoveryRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'airingAtGreater')
    ..aOS(3, _omitFieldNames ? '' : 'nextSeason')
    ..aI(4, _omitFieldNames ? '' : 'nextSeasonYear')
    ..aOB(5, _omitFieldNames ? '' : 'isAdult')
    ..aI(6, _omitFieldNames ? '' : 'storiesMinCreatedAt')
    ..p<$core.int>(
        7, _omitFieldNames ? '' : 'airingMediaIds', $pb.PbFieldType.K3)
    ..aI(8, _omitFieldNames ? '' : 'airingAtLesser')
    ..aOS(9, _omitFieldNames ? '' : 'currentSeason')
    ..aI(10, _omitFieldNames ? '' : 'currentSeasonYear')
    ..aI(11, _omitFieldNames ? '' : 'mangaStartDateGreater')
    ..aI(12, _omitFieldNames ? '' : 'mangaStartDateLesser')
    ..aI(13, _omitFieldNames ? '' : 'mangaEndDateGreater')
    ..aI(14, _omitFieldNames ? '' : 'viewerId')
    ..pPS(15, _omitFieldNames ? '' : 'sections')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetHomeDiscoveryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetHomeDiscoveryRequest copyWith(
          void Function(GetHomeDiscoveryRequest) updates) =>
      super.copyWith((message) => updates(message as GetHomeDiscoveryRequest))
          as GetHomeDiscoveryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetHomeDiscoveryRequest() / GetHomeDiscoveryRequest.new instead')
  static GetHomeDiscoveryRequest create() => GetHomeDiscoveryRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetHomeDiscoveryRequest._();
  @$core.override
  GetHomeDiscoveryRequest createEmptyInstance() => GetHomeDiscoveryRequest._();
  @$core.pragma('dart2js:noInline')
  static GetHomeDiscoveryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetHomeDiscoveryRequest>(
          GetHomeDiscoveryRequest.$_createMessage);
  static GetHomeDiscoveryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get airingAtGreater => $_getIZ(0);
  @$pb.TagNumber(1)
  set airingAtGreater($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAiringAtGreater() => $_has(0);
  @$pb.TagNumber(1)
  void clearAiringAtGreater() => $_clearField(1);

  @$pb.TagNumber(3)
  $core.String get nextSeason => $_getSZ(1);
  @$pb.TagNumber(3)
  set nextSeason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(3)
  $core.bool hasNextSeason() => $_has(1);
  @$pb.TagNumber(3)
  void clearNextSeason() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get nextSeasonYear => $_getIZ(2);
  @$pb.TagNumber(4)
  set nextSeasonYear($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(4)
  $core.bool hasNextSeasonYear() => $_has(2);
  @$pb.TagNumber(4)
  void clearNextSeasonYear() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isAdult => $_getBF(3);
  @$pb.TagNumber(5)
  set isAdult($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(5)
  $core.bool hasIsAdult() => $_has(3);
  @$pb.TagNumber(5)
  void clearIsAdult() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get storiesMinCreatedAt => $_getIZ(4);
  @$pb.TagNumber(6)
  set storiesMinCreatedAt($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(6)
  $core.bool hasStoriesMinCreatedAt() => $_has(4);
  @$pb.TagNumber(6)
  void clearStoriesMinCreatedAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<$core.int> get airingMediaIds => $_getList(5);

  @$pb.TagNumber(8)
  $core.int get airingAtLesser => $_getIZ(6);
  @$pb.TagNumber(8)
  set airingAtLesser($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(8)
  $core.bool hasAiringAtLesser() => $_has(6);
  @$pb.TagNumber(8)
  void clearAiringAtLesser() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get currentSeason => $_getSZ(7);
  @$pb.TagNumber(9)
  set currentSeason($core.String value) => $_setString(7, value);
  @$pb.TagNumber(9)
  $core.bool hasCurrentSeason() => $_has(7);
  @$pb.TagNumber(9)
  void clearCurrentSeason() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get currentSeasonYear => $_getIZ(8);
  @$pb.TagNumber(10)
  set currentSeasonYear($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(10)
  $core.bool hasCurrentSeasonYear() => $_has(8);
  @$pb.TagNumber(10)
  void clearCurrentSeasonYear() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get mangaStartDateGreater => $_getIZ(9);
  @$pb.TagNumber(11)
  set mangaStartDateGreater($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(11)
  $core.bool hasMangaStartDateGreater() => $_has(9);
  @$pb.TagNumber(11)
  void clearMangaStartDateGreater() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get mangaStartDateLesser => $_getIZ(10);
  @$pb.TagNumber(12)
  set mangaStartDateLesser($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(12)
  $core.bool hasMangaStartDateLesser() => $_has(10);
  @$pb.TagNumber(12)
  void clearMangaStartDateLesser() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get mangaEndDateGreater => $_getIZ(11);
  @$pb.TagNumber(13)
  set mangaEndDateGreater($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(13)
  $core.bool hasMangaEndDateGreater() => $_has(11);
  @$pb.TagNumber(13)
  void clearMangaEndDateGreater() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get viewerId => $_getIZ(12);
  @$pb.TagNumber(14)
  set viewerId($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(14)
  $core.bool hasViewerId() => $_has(12);
  @$pb.TagNumber(14)
  void clearViewerId() => $_clearField(14);

  @$pb.TagNumber(15)
  $pb.PbList<$core.String> get sections => $_getList(13);
}

class GetHomeDiscoveryResponse extends $pb.GeneratedMessage {
  factory GetHomeDiscoveryResponse({
    $core.Iterable<$12.UserActivity>? stories,
    $core.Iterable<AiringScheduleItem>? airingSoon,
    $core.Iterable<$10.MediaMin>? trendingAnime,
    $core.Iterable<$10.MediaMin>? trendingManga,
    $core.Iterable<$10.MediaMin>? nextSeasonAnime,
    $core.Iterable<$10.MediaMin>? newlyAddedAnime,
    $core.Iterable<$10.MediaMin>? newlyAddedManga,
    $core.String? error,
    $core.bool? trendingAnimeHasNextPage,
    $core.bool? trendingMangaHasNextPage,
    $core.bool? nextSeasonAnimeHasNextPage,
    $core.bool? newlyAddedAnimeHasNextPage,
    $core.bool? newlyAddedMangaHasNextPage,
    $core.Iterable<$10.MediaMin>? currentSeasonAnime,
    $core.bool? currentSeasonAnimeHasNextPage,
    $core.Iterable<$10.MediaMin>? newThisYearManga,
    $core.bool? newThisYearMangaHasNextPage,
    $core.Iterable<$10.MediaMin>? recentlyFinishedManga,
    $core.bool? recentlyFinishedMangaHasNextPage,
    $core.Iterable<$10.MediaMin>? recommendedAnime,
    $core.Iterable<$10.MediaMin>? recommendedManga,
    $core.int? catalogUpdatedAt,
    $core.int? recommendationsUpdatedAt,
    $core.Iterable<$core.String>? fetchedSections,
  }) {
    final result = GetHomeDiscoveryResponse._();
    if (stories != null) result.stories.addAll(stories);
    if (airingSoon != null) result.airingSoon.addAll(airingSoon);
    if (trendingAnime != null) result.trendingAnime.addAll(trendingAnime);
    if (trendingManga != null) result.trendingManga.addAll(trendingManga);
    if (nextSeasonAnime != null) result.nextSeasonAnime.addAll(nextSeasonAnime);
    if (newlyAddedAnime != null) result.newlyAddedAnime.addAll(newlyAddedAnime);
    if (newlyAddedManga != null) result.newlyAddedManga.addAll(newlyAddedManga);
    if (error != null) result.error = error;
    if (trendingAnimeHasNextPage != null)
      result.trendingAnimeHasNextPage = trendingAnimeHasNextPage;
    if (trendingMangaHasNextPage != null)
      result.trendingMangaHasNextPage = trendingMangaHasNextPage;
    if (nextSeasonAnimeHasNextPage != null)
      result.nextSeasonAnimeHasNextPage = nextSeasonAnimeHasNextPage;
    if (newlyAddedAnimeHasNextPage != null)
      result.newlyAddedAnimeHasNextPage = newlyAddedAnimeHasNextPage;
    if (newlyAddedMangaHasNextPage != null)
      result.newlyAddedMangaHasNextPage = newlyAddedMangaHasNextPage;
    if (currentSeasonAnime != null)
      result.currentSeasonAnime.addAll(currentSeasonAnime);
    if (currentSeasonAnimeHasNextPage != null)
      result.currentSeasonAnimeHasNextPage = currentSeasonAnimeHasNextPage;
    if (newThisYearManga != null)
      result.newThisYearManga.addAll(newThisYearManga);
    if (newThisYearMangaHasNextPage != null)
      result.newThisYearMangaHasNextPage = newThisYearMangaHasNextPage;
    if (recentlyFinishedManga != null)
      result.recentlyFinishedManga.addAll(recentlyFinishedManga);
    if (recentlyFinishedMangaHasNextPage != null)
      result.recentlyFinishedMangaHasNextPage =
          recentlyFinishedMangaHasNextPage;
    if (recommendedAnime != null)
      result.recommendedAnime.addAll(recommendedAnime);
    if (recommendedManga != null)
      result.recommendedManga.addAll(recommendedManga);
    if (catalogUpdatedAt != null) result.catalogUpdatedAt = catalogUpdatedAt;
    if (recommendationsUpdatedAt != null)
      result.recommendationsUpdatedAt = recommendationsUpdatedAt;
    if (fetchedSections != null) result.fetchedSections.addAll(fetchedSections);
    return result;
  }

  GetHomeDiscoveryResponse._();

  factory GetHomeDiscoveryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetHomeDiscoveryResponse()..mergeFromBuffer(data, registry);
  factory GetHomeDiscoveryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetHomeDiscoveryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetHomeDiscoveryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetHomeDiscoveryResponse.$_createMessage)
    ..pPM<$12.UserActivity>(1, _omitFieldNames ? '' : 'stories',
        subBuilder: $12.UserActivity.$_createMessage)
    ..pPM<AiringScheduleItem>(2, _omitFieldNames ? '' : 'airingSoon',
        subBuilder: AiringScheduleItem.$_createMessage)
    ..pPM<$10.MediaMin>(3, _omitFieldNames ? '' : 'trendingAnime',
        subBuilder: $10.MediaMin.$_createMessage)
    ..pPM<$10.MediaMin>(4, _omitFieldNames ? '' : 'trendingManga',
        subBuilder: $10.MediaMin.$_createMessage)
    ..pPM<$10.MediaMin>(5, _omitFieldNames ? '' : 'nextSeasonAnime',
        subBuilder: $10.MediaMin.$_createMessage)
    ..pPM<$10.MediaMin>(6, _omitFieldNames ? '' : 'newlyAddedAnime',
        subBuilder: $10.MediaMin.$_createMessage)
    ..pPM<$10.MediaMin>(7, _omitFieldNames ? '' : 'newlyAddedManga',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOS(8, _omitFieldNames ? '' : 'error')
    ..aOB(9, _omitFieldNames ? '' : 'trendingAnimeHasNextPage')
    ..aOB(10, _omitFieldNames ? '' : 'trendingMangaHasNextPage')
    ..aOB(11, _omitFieldNames ? '' : 'nextSeasonAnimeHasNextPage')
    ..aOB(12, _omitFieldNames ? '' : 'newlyAddedAnimeHasNextPage')
    ..aOB(13, _omitFieldNames ? '' : 'newlyAddedMangaHasNextPage')
    ..pPM<$10.MediaMin>(14, _omitFieldNames ? '' : 'currentSeasonAnime',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOB(15, _omitFieldNames ? '' : 'currentSeasonAnimeHasNextPage')
    ..pPM<$10.MediaMin>(16, _omitFieldNames ? '' : 'newThisYearManga',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOB(17, _omitFieldNames ? '' : 'newThisYearMangaHasNextPage')
    ..pPM<$10.MediaMin>(18, _omitFieldNames ? '' : 'recentlyFinishedManga',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOB(19, _omitFieldNames ? '' : 'recentlyFinishedMangaHasNextPage')
    ..pPM<$10.MediaMin>(20, _omitFieldNames ? '' : 'recommendedAnime',
        subBuilder: $10.MediaMin.$_createMessage)
    ..pPM<$10.MediaMin>(21, _omitFieldNames ? '' : 'recommendedManga',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aI(22, _omitFieldNames ? '' : 'catalogUpdatedAt')
    ..aI(23, _omitFieldNames ? '' : 'recommendationsUpdatedAt')
    ..pPS(24, _omitFieldNames ? '' : 'fetchedSections')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetHomeDiscoveryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetHomeDiscoveryResponse copyWith(
          void Function(GetHomeDiscoveryResponse) updates) =>
      super.copyWith((message) => updates(message as GetHomeDiscoveryResponse))
          as GetHomeDiscoveryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetHomeDiscoveryResponse() / GetHomeDiscoveryResponse.new instead')
  static GetHomeDiscoveryResponse create() => GetHomeDiscoveryResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetHomeDiscoveryResponse._();
  @$core.override
  GetHomeDiscoveryResponse createEmptyInstance() =>
      GetHomeDiscoveryResponse._();
  @$core.pragma('dart2js:noInline')
  static GetHomeDiscoveryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetHomeDiscoveryResponse>(
          GetHomeDiscoveryResponse.$_createMessage);
  static GetHomeDiscoveryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$12.UserActivity> get stories => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<AiringScheduleItem> get airingSoon => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$10.MediaMin> get trendingAnime => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$10.MediaMin> get trendingManga => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$10.MediaMin> get nextSeasonAnime => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<$10.MediaMin> get newlyAddedAnime => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<$10.MediaMin> get newlyAddedManga => $_getList(6);

  @$pb.TagNumber(8)
  $core.String get error => $_getSZ(7);
  @$pb.TagNumber(8)
  set error($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasError() => $_has(7);
  @$pb.TagNumber(8)
  void clearError() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get trendingAnimeHasNextPage => $_getBF(8);
  @$pb.TagNumber(9)
  set trendingAnimeHasNextPage($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTrendingAnimeHasNextPage() => $_has(8);
  @$pb.TagNumber(9)
  void clearTrendingAnimeHasNextPage() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get trendingMangaHasNextPage => $_getBF(9);
  @$pb.TagNumber(10)
  set trendingMangaHasNextPage($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTrendingMangaHasNextPage() => $_has(9);
  @$pb.TagNumber(10)
  void clearTrendingMangaHasNextPage() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get nextSeasonAnimeHasNextPage => $_getBF(10);
  @$pb.TagNumber(11)
  set nextSeasonAnimeHasNextPage($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasNextSeasonAnimeHasNextPage() => $_has(10);
  @$pb.TagNumber(11)
  void clearNextSeasonAnimeHasNextPage() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get newlyAddedAnimeHasNextPage => $_getBF(11);
  @$pb.TagNumber(12)
  set newlyAddedAnimeHasNextPage($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasNewlyAddedAnimeHasNextPage() => $_has(11);
  @$pb.TagNumber(12)
  void clearNewlyAddedAnimeHasNextPage() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get newlyAddedMangaHasNextPage => $_getBF(12);
  @$pb.TagNumber(13)
  set newlyAddedMangaHasNextPage($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasNewlyAddedMangaHasNextPage() => $_has(12);
  @$pb.TagNumber(13)
  void clearNewlyAddedMangaHasNextPage() => $_clearField(13);

  @$pb.TagNumber(14)
  $pb.PbList<$10.MediaMin> get currentSeasonAnime => $_getList(13);

  @$pb.TagNumber(15)
  $core.bool get currentSeasonAnimeHasNextPage => $_getBF(14);
  @$pb.TagNumber(15)
  set currentSeasonAnimeHasNextPage($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasCurrentSeasonAnimeHasNextPage() => $_has(14);
  @$pb.TagNumber(15)
  void clearCurrentSeasonAnimeHasNextPage() => $_clearField(15);

  @$pb.TagNumber(16)
  $pb.PbList<$10.MediaMin> get newThisYearManga => $_getList(15);

  @$pb.TagNumber(17)
  $core.bool get newThisYearMangaHasNextPage => $_getBF(16);
  @$pb.TagNumber(17)
  set newThisYearMangaHasNextPage($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasNewThisYearMangaHasNextPage() => $_has(16);
  @$pb.TagNumber(17)
  void clearNewThisYearMangaHasNextPage() => $_clearField(17);

  @$pb.TagNumber(18)
  $pb.PbList<$10.MediaMin> get recentlyFinishedManga => $_getList(17);

  @$pb.TagNumber(19)
  $core.bool get recentlyFinishedMangaHasNextPage => $_getBF(18);
  @$pb.TagNumber(19)
  set recentlyFinishedMangaHasNextPage($core.bool value) =>
      $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasRecentlyFinishedMangaHasNextPage() => $_has(18);
  @$pb.TagNumber(19)
  void clearRecentlyFinishedMangaHasNextPage() => $_clearField(19);

  @$pb.TagNumber(20)
  $pb.PbList<$10.MediaMin> get recommendedAnime => $_getList(19);

  @$pb.TagNumber(21)
  $pb.PbList<$10.MediaMin> get recommendedManga => $_getList(20);

  @$pb.TagNumber(22)
  $core.int get catalogUpdatedAt => $_getIZ(21);
  @$pb.TagNumber(22)
  set catalogUpdatedAt($core.int value) => $_setSignedInt32(21, value);
  @$pb.TagNumber(22)
  $core.bool hasCatalogUpdatedAt() => $_has(21);
  @$pb.TagNumber(22)
  void clearCatalogUpdatedAt() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.int get recommendationsUpdatedAt => $_getIZ(22);
  @$pb.TagNumber(23)
  set recommendationsUpdatedAt($core.int value) => $_setSignedInt32(22, value);
  @$pb.TagNumber(23)
  $core.bool hasRecommendationsUpdatedAt() => $_has(22);
  @$pb.TagNumber(23)
  void clearRecommendationsUpdatedAt() => $_clearField(23);

  @$pb.TagNumber(24)
  $pb.PbList<$core.String> get fetchedSections => $_getList(23);
}

class GetDiscoverySectionPageRequest extends $pb.GeneratedMessage {
  factory GetDiscoverySectionPageRequest({
    $core.String? section,
    $core.int? page,
    $core.int? perPage,
    $core.String? nextSeason,
    $core.int? nextSeasonYear,
    $core.bool? isAdult,
    $core.String? currentSeason,
    $core.int? currentSeasonYear,
    $core.int? startDateGreater,
    $core.int? startDateLesser,
    $core.int? endDateGreater,
  }) {
    final result = GetDiscoverySectionPageRequest._();
    if (section != null) result.section = section;
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    if (nextSeason != null) result.nextSeason = nextSeason;
    if (nextSeasonYear != null) result.nextSeasonYear = nextSeasonYear;
    if (isAdult != null) result.isAdult = isAdult;
    if (currentSeason != null) result.currentSeason = currentSeason;
    if (currentSeasonYear != null) result.currentSeasonYear = currentSeasonYear;
    if (startDateGreater != null) result.startDateGreater = startDateGreater;
    if (startDateLesser != null) result.startDateLesser = startDateLesser;
    if (endDateGreater != null) result.endDateGreater = endDateGreater;
    return result;
  }

  GetDiscoverySectionPageRequest._();

  factory GetDiscoverySectionPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscoverySectionPageRequest()..mergeFromBuffer(data, registry);
  factory GetDiscoverySectionPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscoverySectionPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDiscoverySectionPageRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetDiscoverySectionPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'section')
    ..aI(2, _omitFieldNames ? '' : 'page')
    ..aI(3, _omitFieldNames ? '' : 'perPage')
    ..aOS(4, _omitFieldNames ? '' : 'nextSeason')
    ..aI(5, _omitFieldNames ? '' : 'nextSeasonYear')
    ..aOB(6, _omitFieldNames ? '' : 'isAdult')
    ..aOS(7, _omitFieldNames ? '' : 'currentSeason')
    ..aI(8, _omitFieldNames ? '' : 'currentSeasonYear')
    ..aI(9, _omitFieldNames ? '' : 'startDateGreater')
    ..aI(10, _omitFieldNames ? '' : 'startDateLesser')
    ..aI(11, _omitFieldNames ? '' : 'endDateGreater')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscoverySectionPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscoverySectionPageRequest copyWith(
          void Function(GetDiscoverySectionPageRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetDiscoverySectionPageRequest))
          as GetDiscoverySectionPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDiscoverySectionPageRequest() / GetDiscoverySectionPageRequest.new instead')
  static GetDiscoverySectionPageRequest create() =>
      GetDiscoverySectionPageRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDiscoverySectionPageRequest._();
  @$core.override
  GetDiscoverySectionPageRequest createEmptyInstance() =>
      GetDiscoverySectionPageRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDiscoverySectionPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDiscoverySectionPageRequest>(
          GetDiscoverySectionPageRequest.$_createMessage);
  static GetDiscoverySectionPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get section => $_getSZ(0);
  @$pb.TagNumber(1)
  set section($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSection() => $_has(0);
  @$pb.TagNumber(1)
  void clearSection() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get page => $_getIZ(1);
  @$pb.TagNumber(2)
  set page($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get perPage => $_getIZ(2);
  @$pb.TagNumber(3)
  set perPage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPerPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerPage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get nextSeason => $_getSZ(3);
  @$pb.TagNumber(4)
  set nextSeason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNextSeason() => $_has(3);
  @$pb.TagNumber(4)
  void clearNextSeason() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get nextSeasonYear => $_getIZ(4);
  @$pb.TagNumber(5)
  set nextSeasonYear($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasNextSeasonYear() => $_has(4);
  @$pb.TagNumber(5)
  void clearNextSeasonYear() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isAdult => $_getBF(5);
  @$pb.TagNumber(6)
  set isAdult($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsAdult() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsAdult() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get currentSeason => $_getSZ(6);
  @$pb.TagNumber(7)
  set currentSeason($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCurrentSeason() => $_has(6);
  @$pb.TagNumber(7)
  void clearCurrentSeason() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get currentSeasonYear => $_getIZ(7);
  @$pb.TagNumber(8)
  set currentSeasonYear($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCurrentSeasonYear() => $_has(7);
  @$pb.TagNumber(8)
  void clearCurrentSeasonYear() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get startDateGreater => $_getIZ(8);
  @$pb.TagNumber(9)
  set startDateGreater($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStartDateGreater() => $_has(8);
  @$pb.TagNumber(9)
  void clearStartDateGreater() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get startDateLesser => $_getIZ(9);
  @$pb.TagNumber(10)
  set startDateLesser($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasStartDateLesser() => $_has(9);
  @$pb.TagNumber(10)
  void clearStartDateLesser() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get endDateGreater => $_getIZ(10);
  @$pb.TagNumber(11)
  set endDateGreater($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasEndDateGreater() => $_has(10);
  @$pb.TagNumber(11)
  void clearEndDateGreater() => $_clearField(11);
}

class GetDiscoverySectionPageResponse extends $pb.GeneratedMessage {
  factory GetDiscoverySectionPageResponse({
    $core.Iterable<$10.MediaMin>? media,
    $5.PageInfo? pageInfo,
    $core.String? error,
  }) {
    final result = GetDiscoverySectionPageResponse._();
    if (media != null) result.media.addAll(media);
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (error != null) result.error = error;
    return result;
  }

  GetDiscoverySectionPageResponse._();

  factory GetDiscoverySectionPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscoverySectionPageResponse()..mergeFromBuffer(data, registry);
  factory GetDiscoverySectionPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscoverySectionPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDiscoverySectionPageResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetDiscoverySectionPageResponse.$_createMessage)
    ..pPM<$10.MediaMin>(1, _omitFieldNames ? '' : 'media',
        subBuilder: $10.MediaMin.$_createMessage)
    ..aOM<$5.PageInfo>(2, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscoverySectionPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscoverySectionPageResponse copyWith(
          void Function(GetDiscoverySectionPageResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetDiscoverySectionPageResponse))
          as GetDiscoverySectionPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDiscoverySectionPageResponse() / GetDiscoverySectionPageResponse.new instead')
  static GetDiscoverySectionPageResponse create() =>
      GetDiscoverySectionPageResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDiscoverySectionPageResponse._();
  @$core.override
  GetDiscoverySectionPageResponse createEmptyInstance() =>
      GetDiscoverySectionPageResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDiscoverySectionPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDiscoverySectionPageResponse>(
          GetDiscoverySectionPageResponse.$_createMessage);
  static GetDiscoverySectionPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$10.MediaMin> get media => $_getList(0);

  @$pb.TagNumber(2)
  $5.PageInfo get pageInfo => $_getN(1);
  @$pb.TagNumber(2)
  set pageInfo($5.PageInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPageInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  $5.PageInfo ensurePageInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class GetActivityFeedRequest extends $pb.GeneratedMessage {
  factory GetActivityFeedRequest({
    $core.int? page,
    $core.int? perPage,
    $core.bool? isFollowing,
    $core.bool? hasReplies,
    $core.Iterable<$core.String>? typeIn,
  }) {
    final result = GetActivityFeedRequest._();
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    if (isFollowing != null) result.isFollowing = isFollowing;
    if (hasReplies != null) result.hasReplies = hasReplies;
    if (typeIn != null) result.typeIn.addAll(typeIn);
    return result;
  }

  GetActivityFeedRequest._();

  factory GetActivityFeedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityFeedRequest()..mergeFromBuffer(data, registry);
  factory GetActivityFeedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityFeedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetActivityFeedRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetActivityFeedRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aI(2, _omitFieldNames ? '' : 'perPage')
    ..aOB(3, _omitFieldNames ? '' : 'isFollowing')
    ..aOB(4, _omitFieldNames ? '' : 'hasReplies')
    ..pPS(5, _omitFieldNames ? '' : 'typeIn')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityFeedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityFeedRequest copyWith(
          void Function(GetActivityFeedRequest) updates) =>
      super.copyWith((message) => updates(message as GetActivityFeedRequest))
          as GetActivityFeedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetActivityFeedRequest() / GetActivityFeedRequest.new instead')
  static GetActivityFeedRequest create() => GetActivityFeedRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetActivityFeedRequest._();
  @$core.override
  GetActivityFeedRequest createEmptyInstance() => GetActivityFeedRequest._();
  @$core.pragma('dart2js:noInline')
  static GetActivityFeedRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetActivityFeedRequest>(
          GetActivityFeedRequest.$_createMessage);
  static GetActivityFeedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get perPage => $_getIZ(1);
  @$pb.TagNumber(2)
  set perPage($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPerPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPerPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get isFollowing => $_getBF(2);
  @$pb.TagNumber(3)
  set isFollowing($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsFollowing() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsFollowing() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get hasReplies => $_getBF(3);
  @$pb.TagNumber(4)
  set hasReplies($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHasReplies() => $_has(3);
  @$pb.TagNumber(4)
  void clearHasReplies() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get typeIn => $_getList(4);
}

class GetActivityFeedResponse extends $pb.GeneratedMessage {
  factory GetActivityFeedResponse({
    $5.PageInfo? pageInfo,
    $core.Iterable<$12.UserActivity>? activities,
    $core.String? error,
  }) {
    final result = GetActivityFeedResponse._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (activities != null) result.activities.addAll(activities);
    if (error != null) result.error = error;
    return result;
  }

  GetActivityFeedResponse._();

  factory GetActivityFeedResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityFeedResponse()..mergeFromBuffer(data, registry);
  factory GetActivityFeedResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetActivityFeedResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetActivityFeedResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetActivityFeedResponse.$_createMessage)
    ..aOM<$5.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..pPM<$12.UserActivity>(2, _omitFieldNames ? '' : 'activities',
        subBuilder: $12.UserActivity.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityFeedResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetActivityFeedResponse copyWith(
          void Function(GetActivityFeedResponse) updates) =>
      super.copyWith((message) => updates(message as GetActivityFeedResponse))
          as GetActivityFeedResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetActivityFeedResponse() / GetActivityFeedResponse.new instead')
  static GetActivityFeedResponse create() => GetActivityFeedResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetActivityFeedResponse._();
  @$core.override
  GetActivityFeedResponse createEmptyInstance() => GetActivityFeedResponse._();
  @$core.pragma('dart2js:noInline')
  static GetActivityFeedResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetActivityFeedResponse>(
          GetActivityFeedResponse.$_createMessage);
  static GetActivityFeedResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $5.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($5.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $5.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$12.UserActivity> get activities => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class GetNotificationsRequest extends $pb.GeneratedMessage {
  factory GetNotificationsRequest({
    $core.int? page,
    $core.int? perPage,
    $core.Iterable<$core.String>? typeIn,
    $core.bool? resetNotificationCount,
  }) {
    final result = GetNotificationsRequest._();
    if (page != null) result.page = page;
    if (perPage != null) result.perPage = perPage;
    if (typeIn != null) result.typeIn.addAll(typeIn);
    if (resetNotificationCount != null)
      result.resetNotificationCount = resetNotificationCount;
    return result;
  }

  GetNotificationsRequest._();

  factory GetNotificationsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNotificationsRequest()..mergeFromBuffer(data, registry);
  factory GetNotificationsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNotificationsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetNotificationsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetNotificationsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'page')
    ..aI(2, _omitFieldNames ? '' : 'perPage')
    ..pPS(3, _omitFieldNames ? '' : 'typeIn')
    ..aOB(4, _omitFieldNames ? '' : 'resetNotificationCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNotificationsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNotificationsRequest copyWith(
          void Function(GetNotificationsRequest) updates) =>
      super.copyWith((message) => updates(message as GetNotificationsRequest))
          as GetNotificationsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetNotificationsRequest() / GetNotificationsRequest.new instead')
  static GetNotificationsRequest create() => GetNotificationsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetNotificationsRequest._();
  @$core.override
  GetNotificationsRequest createEmptyInstance() => GetNotificationsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetNotificationsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetNotificationsRequest>(
          GetNotificationsRequest.$_createMessage);
  static GetNotificationsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get page => $_getIZ(0);
  @$pb.TagNumber(1)
  set page($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get perPage => $_getIZ(1);
  @$pb.TagNumber(2)
  set perPage($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPerPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPerPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get typeIn => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get resetNotificationCount => $_getBF(3);
  @$pb.TagNumber(4)
  set resetNotificationCount($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasResetNotificationCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearResetNotificationCount() => $_clearField(4);
}

class GetNotificationsResponse extends $pb.GeneratedMessage {
  factory GetNotificationsResponse({
    $5.PageInfo? pageInfo,
    $core.Iterable<$13.NotificationItem>? notifications,
    $core.String? error,
  }) {
    final result = GetNotificationsResponse._();
    if (pageInfo != null) result.pageInfo = pageInfo;
    if (notifications != null) result.notifications.addAll(notifications);
    if (error != null) result.error = error;
    return result;
  }

  GetNotificationsResponse._();

  factory GetNotificationsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNotificationsResponse()..mergeFromBuffer(data, registry);
  factory GetNotificationsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNotificationsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetNotificationsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetNotificationsResponse.$_createMessage)
    ..aOM<$5.PageInfo>(1, _omitFieldNames ? '' : 'pageInfo',
        subBuilder: $5.PageInfo.$_createMessage)
    ..pPM<$13.NotificationItem>(2, _omitFieldNames ? '' : 'notifications',
        subBuilder: $13.NotificationItem.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNotificationsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNotificationsResponse copyWith(
          void Function(GetNotificationsResponse) updates) =>
      super.copyWith((message) => updates(message as GetNotificationsResponse))
          as GetNotificationsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetNotificationsResponse() / GetNotificationsResponse.new instead')
  static GetNotificationsResponse create() => GetNotificationsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetNotificationsResponse._();
  @$core.override
  GetNotificationsResponse createEmptyInstance() =>
      GetNotificationsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetNotificationsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetNotificationsResponse>(
          GetNotificationsResponse.$_createMessage);
  static GetNotificationsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $5.PageInfo get pageInfo => $_getN(0);
  @$pb.TagNumber(1)
  set pageInfo($5.PageInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPageInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  $5.PageInfo ensurePageInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$13.NotificationItem> get notifications => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class GetUnreadNotificationCountResponse extends $pb.GeneratedMessage {
  factory GetUnreadNotificationCountResponse({
    $core.int? unreadCount,
    $core.String? error,
  }) {
    final result = GetUnreadNotificationCountResponse._();
    if (unreadCount != null) result.unreadCount = unreadCount;
    if (error != null) result.error = error;
    return result;
  }

  GetUnreadNotificationCountResponse._();

  factory GetUnreadNotificationCountResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUnreadNotificationCountResponse()..mergeFromBuffer(data, registry);
  factory GetUnreadNotificationCountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUnreadNotificationCountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUnreadNotificationCountResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: GetUnreadNotificationCountResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'unreadCount')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUnreadNotificationCountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUnreadNotificationCountResponse copyWith(
          void Function(GetUnreadNotificationCountResponse) updates) =>
      super.copyWith((message) =>
              updates(message as GetUnreadNotificationCountResponse))
          as GetUnreadNotificationCountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetUnreadNotificationCountResponse() / GetUnreadNotificationCountResponse.new instead')
  static GetUnreadNotificationCountResponse create() =>
      GetUnreadNotificationCountResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetUnreadNotificationCountResponse._();
  @$core.override
  GetUnreadNotificationCountResponse createEmptyInstance() =>
      GetUnreadNotificationCountResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUnreadNotificationCountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUnreadNotificationCountResponse>(
          GetUnreadNotificationCountResponse.$_createMessage);
  static GetUnreadNotificationCountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get unreadCount => $_getIZ(0);
  @$pb.TagNumber(1)
  set unreadCount($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUnreadCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearUnreadCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class RespondFollowRequestRequest extends $pb.GeneratedMessage {
  factory RespondFollowRequestRequest({
    $core.int? userId,
    $core.bool? approve,
  }) {
    final result = RespondFollowRequestRequest._();
    if (userId != null) result.userId = userId;
    if (approve != null) result.approve = approve;
    return result;
  }

  RespondFollowRequestRequest._();

  factory RespondFollowRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFollowRequestRequest()..mergeFromBuffer(data, registry);
  factory RespondFollowRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFollowRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondFollowRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: RespondFollowRequestRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOB(2, _omitFieldNames ? '' : 'approve')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFollowRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFollowRequestRequest copyWith(
          void Function(RespondFollowRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RespondFollowRequestRequest))
          as RespondFollowRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondFollowRequestRequest() / RespondFollowRequestRequest.new instead')
  static RespondFollowRequestRequest create() =>
      RespondFollowRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RespondFollowRequestRequest._();
  @$core.override
  RespondFollowRequestRequest createEmptyInstance() =>
      RespondFollowRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static RespondFollowRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondFollowRequestRequest>(
          RespondFollowRequestRequest.$_createMessage);
  static RespondFollowRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get approve => $_getBF(1);
  @$pb.TagNumber(2)
  set approve($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasApprove() => $_has(1);
  @$pb.TagNumber(2)
  void clearApprove() => $_clearField(2);
}

class RespondFollowRequestResponse extends $pb.GeneratedMessage {
  factory RespondFollowRequestResponse({
    $core.int? userId,
    $core.bool? isFollower,
    $core.String? error,
  }) {
    final result = RespondFollowRequestResponse._();
    if (userId != null) result.userId = userId;
    if (isFollower != null) result.isFollower = isFollower;
    if (error != null) result.error = error;
    return result;
  }

  RespondFollowRequestResponse._();

  factory RespondFollowRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFollowRequestResponse()..mergeFromBuffer(data, registry);
  factory RespondFollowRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFollowRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondFollowRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: RespondFollowRequestResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'userId')
    ..aOB(2, _omitFieldNames ? '' : 'isFollower')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFollowRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFollowRequestResponse copyWith(
          void Function(RespondFollowRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RespondFollowRequestResponse))
          as RespondFollowRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondFollowRequestResponse() / RespondFollowRequestResponse.new instead')
  static RespondFollowRequestResponse create() =>
      RespondFollowRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RespondFollowRequestResponse._();
  @$core.override
  RespondFollowRequestResponse createEmptyInstance() =>
      RespondFollowRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static RespondFollowRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondFollowRequestResponse>(
          RespondFollowRequestResponse.$_createMessage);
  static RespondFollowRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userId => $_getIZ(0);
  @$pb.TagNumber(1)
  set userId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isFollower => $_getBF(1);
  @$pb.TagNumber(2)
  set isFollower($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsFollower() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsFollower() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class UpdateUserOptionsRequest extends $pb.GeneratedMessage {
  factory UpdateUserOptionsRequest({
    $core.String? titleLanguage,
    $core.String? staffNameLanguage,
    $core.bool? displayAdultContent,
    $core.bool? includeAdultContentInSearch,
    $core.bool? displayAdultActivities,
    $core.bool? restrictMessagesToFollowing,
    $core.String? timezone,
    $core.int? activityMergeTime,
    $core.String? about,
    $core.bool? airingNotifications,
    $core.Iterable<$1.NotificationOption>? notificationOptions,
  }) {
    final result = UpdateUserOptionsRequest._();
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
    if (timezone != null) result.timezone = timezone;
    if (activityMergeTime != null) result.activityMergeTime = activityMergeTime;
    if (about != null) result.about = about;
    if (airingNotifications != null)
      result.airingNotifications = airingNotifications;
    if (notificationOptions != null)
      result.notificationOptions.addAll(notificationOptions);
    return result;
  }

  UpdateUserOptionsRequest._();

  factory UpdateUserOptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserOptionsRequest()..mergeFromBuffer(data, registry);
  factory UpdateUserOptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserOptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateUserOptionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UpdateUserOptionsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'titleLanguage')
    ..aOS(2, _omitFieldNames ? '' : 'staffNameLanguage')
    ..aOB(3, _omitFieldNames ? '' : 'displayAdultContent')
    ..aOB(4, _omitFieldNames ? '' : 'includeAdultContentInSearch')
    ..aOB(5, _omitFieldNames ? '' : 'displayAdultActivities')
    ..aOB(6, _omitFieldNames ? '' : 'restrictMessagesToFollowing')
    ..aOS(7, _omitFieldNames ? '' : 'timezone')
    ..aI(8, _omitFieldNames ? '' : 'activityMergeTime')
    ..aOS(9, _omitFieldNames ? '' : 'about')
    ..aOB(10, _omitFieldNames ? '' : 'airingNotifications')
    ..pPM<$1.NotificationOption>(
        11, _omitFieldNames ? '' : 'notificationOptions',
        subBuilder: $1.NotificationOption.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserOptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserOptionsRequest copyWith(
          void Function(UpdateUserOptionsRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateUserOptionsRequest))
          as UpdateUserOptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateUserOptionsRequest() / UpdateUserOptionsRequest.new instead')
  static UpdateUserOptionsRequest create() => UpdateUserOptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateUserOptionsRequest._();
  @$core.override
  UpdateUserOptionsRequest createEmptyInstance() =>
      UpdateUserOptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserOptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateUserOptionsRequest>(
          UpdateUserOptionsRequest.$_createMessage);
  static UpdateUserOptionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get titleLanguage => $_getSZ(0);
  @$pb.TagNumber(1)
  set titleLanguage($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitleLanguage() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitleLanguage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get staffNameLanguage => $_getSZ(1);
  @$pb.TagNumber(2)
  set staffNameLanguage($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStaffNameLanguage() => $_has(1);
  @$pb.TagNumber(2)
  void clearStaffNameLanguage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get displayAdultContent => $_getBF(2);
  @$pb.TagNumber(3)
  set displayAdultContent($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDisplayAdultContent() => $_has(2);
  @$pb.TagNumber(3)
  void clearDisplayAdultContent() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get includeAdultContentInSearch => $_getBF(3);
  @$pb.TagNumber(4)
  set includeAdultContentInSearch($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIncludeAdultContentInSearch() => $_has(3);
  @$pb.TagNumber(4)
  void clearIncludeAdultContentInSearch() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get displayAdultActivities => $_getBF(4);
  @$pb.TagNumber(5)
  set displayAdultActivities($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDisplayAdultActivities() => $_has(4);
  @$pb.TagNumber(5)
  void clearDisplayAdultActivities() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get restrictMessagesToFollowing => $_getBF(5);
  @$pb.TagNumber(6)
  set restrictMessagesToFollowing($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRestrictMessagesToFollowing() => $_has(5);
  @$pb.TagNumber(6)
  void clearRestrictMessagesToFollowing() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get timezone => $_getSZ(6);
  @$pb.TagNumber(7)
  set timezone($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTimezone() => $_has(6);
  @$pb.TagNumber(7)
  void clearTimezone() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get activityMergeTime => $_getIZ(7);
  @$pb.TagNumber(8)
  set activityMergeTime($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasActivityMergeTime() => $_has(7);
  @$pb.TagNumber(8)
  void clearActivityMergeTime() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get about => $_getSZ(8);
  @$pb.TagNumber(9)
  set about($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAbout() => $_has(8);
  @$pb.TagNumber(9)
  void clearAbout() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get airingNotifications => $_getBF(9);
  @$pb.TagNumber(10)
  set airingNotifications($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasAiringNotifications() => $_has(9);
  @$pb.TagNumber(10)
  void clearAiringNotifications() => $_clearField(10);

  @$pb.TagNumber(11)
  $pb.PbList<$1.NotificationOption> get notificationOptions => $_getList(10);
}

class UpdateUserOptionsResponse extends $pb.GeneratedMessage {
  factory UpdateUserOptionsResponse({
    $core.String? titleLanguage,
    $core.String? error,
    $core.String? staffNameLanguage,
    $core.bool? displayAdultContent,
    $core.bool? includeAdultContentInSearch,
    $core.bool? displayAdultActivities,
    $core.bool? restrictMessagesToFollowing,
    $core.String? timezone,
    $core.int? activityMergeTime,
    $core.String? about,
    $core.bool? airingNotifications,
    $core.Iterable<$1.NotificationOption>? notificationOptions,
  }) {
    final result = UpdateUserOptionsResponse._();
    if (titleLanguage != null) result.titleLanguage = titleLanguage;
    if (error != null) result.error = error;
    if (staffNameLanguage != null) result.staffNameLanguage = staffNameLanguage;
    if (displayAdultContent != null)
      result.displayAdultContent = displayAdultContent;
    if (includeAdultContentInSearch != null)
      result.includeAdultContentInSearch = includeAdultContentInSearch;
    if (displayAdultActivities != null)
      result.displayAdultActivities = displayAdultActivities;
    if (restrictMessagesToFollowing != null)
      result.restrictMessagesToFollowing = restrictMessagesToFollowing;
    if (timezone != null) result.timezone = timezone;
    if (activityMergeTime != null) result.activityMergeTime = activityMergeTime;
    if (about != null) result.about = about;
    if (airingNotifications != null)
      result.airingNotifications = airingNotifications;
    if (notificationOptions != null)
      result.notificationOptions.addAll(notificationOptions);
    return result;
  }

  UpdateUserOptionsResponse._();

  factory UpdateUserOptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserOptionsResponse()..mergeFromBuffer(data, registry);
  factory UpdateUserOptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserOptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateUserOptionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'goodanime'),
      createEmptyInstance: UpdateUserOptionsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'titleLanguage')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOS(3, _omitFieldNames ? '' : 'staffNameLanguage')
    ..aOB(4, _omitFieldNames ? '' : 'displayAdultContent')
    ..aOB(5, _omitFieldNames ? '' : 'includeAdultContentInSearch')
    ..aOB(6, _omitFieldNames ? '' : 'displayAdultActivities')
    ..aOB(7, _omitFieldNames ? '' : 'restrictMessagesToFollowing')
    ..aOS(8, _omitFieldNames ? '' : 'timezone')
    ..aI(9, _omitFieldNames ? '' : 'activityMergeTime')
    ..aOS(10, _omitFieldNames ? '' : 'about')
    ..aOB(11, _omitFieldNames ? '' : 'airingNotifications')
    ..pPM<$1.NotificationOption>(
        12, _omitFieldNames ? '' : 'notificationOptions',
        subBuilder: $1.NotificationOption.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserOptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserOptionsResponse copyWith(
          void Function(UpdateUserOptionsResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateUserOptionsResponse))
          as UpdateUserOptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateUserOptionsResponse() / UpdateUserOptionsResponse.new instead')
  static UpdateUserOptionsResponse create() => UpdateUserOptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateUserOptionsResponse._();
  @$core.override
  UpdateUserOptionsResponse createEmptyInstance() =>
      UpdateUserOptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserOptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateUserOptionsResponse>(
          UpdateUserOptionsResponse.$_createMessage);
  static UpdateUserOptionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get titleLanguage => $_getSZ(0);
  @$pb.TagNumber(1)
  set titleLanguage($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitleLanguage() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitleLanguage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get staffNameLanguage => $_getSZ(2);
  @$pb.TagNumber(3)
  set staffNameLanguage($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStaffNameLanguage() => $_has(2);
  @$pb.TagNumber(3)
  void clearStaffNameLanguage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get displayAdultContent => $_getBF(3);
  @$pb.TagNumber(4)
  set displayAdultContent($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDisplayAdultContent() => $_has(3);
  @$pb.TagNumber(4)
  void clearDisplayAdultContent() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get includeAdultContentInSearch => $_getBF(4);
  @$pb.TagNumber(5)
  set includeAdultContentInSearch($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIncludeAdultContentInSearch() => $_has(4);
  @$pb.TagNumber(5)
  void clearIncludeAdultContentInSearch() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get displayAdultActivities => $_getBF(5);
  @$pb.TagNumber(6)
  set displayAdultActivities($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDisplayAdultActivities() => $_has(5);
  @$pb.TagNumber(6)
  void clearDisplayAdultActivities() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get restrictMessagesToFollowing => $_getBF(6);
  @$pb.TagNumber(7)
  set restrictMessagesToFollowing($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRestrictMessagesToFollowing() => $_has(6);
  @$pb.TagNumber(7)
  void clearRestrictMessagesToFollowing() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get timezone => $_getSZ(7);
  @$pb.TagNumber(8)
  set timezone($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTimezone() => $_has(7);
  @$pb.TagNumber(8)
  void clearTimezone() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get activityMergeTime => $_getIZ(8);
  @$pb.TagNumber(9)
  set activityMergeTime($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasActivityMergeTime() => $_has(8);
  @$pb.TagNumber(9)
  void clearActivityMergeTime() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get about => $_getSZ(9);
  @$pb.TagNumber(10)
  set about($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasAbout() => $_has(9);
  @$pb.TagNumber(10)
  void clearAbout() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get airingNotifications => $_getBF(10);
  @$pb.TagNumber(11)
  set airingNotifications($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAiringNotifications() => $_has(10);
  @$pb.TagNumber(11)
  void clearAiringNotifications() => $_clearField(11);

  @$pb.TagNumber(12)
  $pb.PbList<$1.NotificationOption> get notificationOptions => $_getList(11);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
