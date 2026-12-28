// This is a generated file - do not edit.
//
// Generated from api.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use fetchMediaListRequestDescriptor instead')
const FetchMediaListRequest$json = {
  '1': 'FetchMediaListRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'sort', '3': 3, '4': 3, '5': 9, '10': 'sort'},
  ],
};

/// Descriptor for `FetchMediaListRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaListRequestDescriptor = $convert.base64Decode(
    'ChVGZXRjaE1lZGlhTGlzdFJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoBVIGdXNlcklkEhIKBHR5cG'
    'UYAiABKAlSBHR5cGUSEgoEc29ydBgDIAMoCVIEc29ydA==');

@$core.Deprecated('Use fetchMediaListResponseDescriptor instead')
const FetchMediaListResponse$json = {
  '1': 'FetchMediaListResponse',
  '2': [
    {
      '1': 'collection',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.MediaListCollection',
      '10': 'collection'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaListResponseDescriptor = $convert.base64Decode(
    'ChZGZXRjaE1lZGlhTGlzdFJlc3BvbnNlEj4KCmNvbGxlY3Rpb24YASABKAsyHi5nb29kYW5pbW'
    'UuTWVkaWFMaXN0Q29sbGVjdGlvblIKY29sbGVjdGlvbhIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use fetchViewerResponseDescriptor instead')
const FetchViewerResponse$json = {
  '1': 'FetchViewerResponse',
  '2': [
    {
      '1': 'viewer',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Viewer',
      '10': 'viewer'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchViewerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchViewerResponseDescriptor = $convert.base64Decode(
    'ChNGZXRjaFZpZXdlclJlc3BvbnNlEikKBnZpZXdlchgBIAEoCzIRLmdvb2RhbmltZS5WaWV3ZX'
    'JSBnZpZXdlchIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use fuzzyDateInputDescriptor instead')
const FuzzyDateInput$json = {
  '1': 'FuzzyDateInput',
  '2': [
    {'1': 'year', '3': 1, '4': 1, '5': 5, '9': 0, '10': 'year', '17': true},
    {'1': 'month', '3': 2, '4': 1, '5': 5, '9': 1, '10': 'month', '17': true},
    {'1': 'day', '3': 3, '4': 1, '5': 5, '9': 2, '10': 'day', '17': true},
  ],
  '8': [
    {'1': '_year'},
    {'1': '_month'},
    {'1': '_day'},
  ],
};

/// Descriptor for `FuzzyDateInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fuzzyDateInputDescriptor = $convert.base64Decode(
    'Cg5GdXp6eURhdGVJbnB1dBIXCgR5ZWFyGAEgASgFSABSBHllYXKIAQESGQoFbW9udGgYAiABKA'
    'VIAVIFbW9udGiIAQESFQoDZGF5GAMgASgFSAJSA2RheYgBAUIHCgVfeWVhckIICgZfbW9udGhC'
    'BgoEX2RheQ==');

@$core.Deprecated('Use customListsInputDescriptor instead')
const CustomListsInput$json = {
  '1': 'CustomListsInput',
  '2': [
    {'1': 'custom_lists', '3': 1, '4': 3, '5': 9, '10': 'customLists'},
  ],
};

/// Descriptor for `CustomListsInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List customListsInputDescriptor = $convert.base64Decode(
    'ChBDdXN0b21MaXN0c0lucHV0EiEKDGN1c3RvbV9saXN0cxgBIAMoCVILY3VzdG9tTGlzdHM=');

@$core.Deprecated('Use saveMediaListEntryRequestDescriptor instead')
const SaveMediaListEntryRequest$json = {
  '1': 'SaveMediaListEntryRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
    {
      '1': 'progress',
      '3': 2,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'progress',
      '17': true
    },
    {'1': 'status', '3': 3, '4': 1, '5': 9, '9': 1, '10': 'status', '17': true},
    {'1': 'score', '3': 4, '4': 1, '5': 1, '9': 2, '10': 'score', '17': true},
    {
      '1': 'started_at',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.goodanime.FuzzyDateInput',
      '9': 3,
      '10': 'startedAt',
      '17': true
    },
    {
      '1': 'completed_at',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.goodanime.FuzzyDateInput',
      '9': 4,
      '10': 'completedAt',
      '17': true
    },
    {
      '1': 'progress_volumes',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 5,
      '10': 'progressVolumes',
      '17': true
    },
    {'1': 'repeat', '3': 8, '4': 1, '5': 5, '9': 6, '10': 'repeat', '17': true},
    {
      '1': 'private',
      '3': 9,
      '4': 1,
      '5': 8,
      '9': 7,
      '10': 'private',
      '17': true
    },
    {
      '1': 'hidden_from_status_lists',
      '3': 10,
      '4': 1,
      '5': 8,
      '9': 8,
      '10': 'hiddenFromStatusLists',
      '17': true
    },
    {'1': 'notes', '3': 11, '4': 1, '5': 9, '9': 9, '10': 'notes', '17': true},
    {
      '1': 'custom_lists',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.goodanime.CustomListsInput',
      '9': 10,
      '10': 'customLists',
      '17': true
    },
  ],
  '8': [
    {'1': '_progress'},
    {'1': '_status'},
    {'1': '_score'},
    {'1': '_started_at'},
    {'1': '_completed_at'},
    {'1': '_progress_volumes'},
    {'1': '_repeat'},
    {'1': '_private'},
    {'1': '_hidden_from_status_lists'},
    {'1': '_notes'},
    {'1': '_custom_lists'},
  ],
};

/// Descriptor for `SaveMediaListEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveMediaListEntryRequestDescriptor = $convert.base64Decode(
    'ChlTYXZlTWVkaWFMaXN0RW50cnlSZXF1ZXN0EhkKCG1lZGlhX2lkGAEgASgFUgdtZWRpYUlkEh'
    '8KCHByb2dyZXNzGAIgASgFSABSCHByb2dyZXNziAEBEhsKBnN0YXR1cxgDIAEoCUgBUgZzdGF0'
    'dXOIAQESGQoFc2NvcmUYBCABKAFIAlIFc2NvcmWIAQESPQoKc3RhcnRlZF9hdBgFIAEoCzIZLm'
    'dvb2RhbmltZS5GdXp6eURhdGVJbnB1dEgDUglzdGFydGVkQXSIAQESQQoMY29tcGxldGVkX2F0'
    'GAYgASgLMhkuZ29vZGFuaW1lLkZ1enp5RGF0ZUlucHV0SARSC2NvbXBsZXRlZEF0iAEBEi4KEH'
    'Byb2dyZXNzX3ZvbHVtZXMYByABKAVIBVIPcHJvZ3Jlc3NWb2x1bWVziAEBEhsKBnJlcGVhdBgI'
    'IAEoBUgGUgZyZXBlYXSIAQESHQoHcHJpdmF0ZRgJIAEoCEgHUgdwcml2YXRliAEBEjwKGGhpZG'
    'Rlbl9mcm9tX3N0YXR1c19saXN0cxgKIAEoCEgIUhVoaWRkZW5Gcm9tU3RhdHVzTGlzdHOIAQES'
    'GQoFbm90ZXMYCyABKAlICVIFbm90ZXOIAQESQwoMY3VzdG9tX2xpc3RzGAwgASgLMhsuZ29vZG'
    'FuaW1lLkN1c3RvbUxpc3RzSW5wdXRIClILY3VzdG9tTGlzdHOIAQFCCwoJX3Byb2dyZXNzQgkK'
    'B19zdGF0dXNCCAoGX3Njb3JlQg0KC19zdGFydGVkX2F0Qg8KDV9jb21wbGV0ZWRfYXRCEwoRX3'
    'Byb2dyZXNzX3ZvbHVtZXNCCQoHX3JlcGVhdEIKCghfcHJpdmF0ZUIbChlfaGlkZGVuX2Zyb21f'
    'c3RhdHVzX2xpc3RzQggKBl9ub3Rlc0IPCg1fY3VzdG9tX2xpc3Rz');

@$core.Deprecated('Use saveMediaListEntryResponseDescriptor instead')
const SaveMediaListEntryResponse$json = {
  '1': 'SaveMediaListEntryResponse',
  '2': [
    {
      '1': 'entry',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.MediaListEntry',
      '10': 'entry'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SaveMediaListEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveMediaListEntryResponseDescriptor =
    $convert.base64Decode(
        'ChpTYXZlTWVkaWFMaXN0RW50cnlSZXNwb25zZRIvCgVlbnRyeRgBIAEoCzIZLmdvb2RhbmltZS'
        '5NZWRpYUxpc3RFbnRyeVIFZW50cnkSFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use fetchMediaDetailsRequestDescriptor instead')
const FetchMediaDetailsRequest$json = {
  '1': 'FetchMediaDetailsRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
  ],
};

/// Descriptor for `FetchMediaDetailsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaDetailsRequestDescriptor =
    $convert.base64Decode(
        'ChhGZXRjaE1lZGlhRGV0YWlsc1JlcXVlc3QSGQoIbWVkaWFfaWQYASABKAVSB21lZGlhSWQ=');

@$core.Deprecated('Use fetchMediaDetailsResponseDescriptor instead')
const FetchMediaDetailsResponse$json = {
  '1': 'FetchMediaDetailsResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Media',
      '10': 'media'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaDetailsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaDetailsResponseDescriptor =
    $convert.base64Decode(
        'ChlGZXRjaE1lZGlhRGV0YWlsc1Jlc3BvbnNlEiYKBW1lZGlhGAEgASgLMhAuZ29vZGFuaW1lLk'
        '1lZGlhUgVtZWRpYRIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use fetchMediaStaffRequestDescriptor instead')
const FetchMediaStaffRequest$json = {
  '1': 'FetchMediaStaffRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `FetchMediaStaffRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaStaffRequestDescriptor =
    $convert.base64Decode(
        'ChZGZXRjaE1lZGlhU3RhZmZSZXF1ZXN0EhkKCG1lZGlhX2lkGAEgASgFUgdtZWRpYUlkEhIKBH'
        'BhZ2UYAiABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYAyABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use fetchMediaStaffResponseDescriptor instead')
const FetchMediaStaffResponse$json = {
  '1': 'FetchMediaStaffResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Media',
      '10': 'media'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaStaffResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaStaffResponseDescriptor =
    $convert.base64Decode(
        'ChdGZXRjaE1lZGlhU3RhZmZSZXNwb25zZRImCgVtZWRpYRgBIAEoCzIQLmdvb2RhbmltZS5NZW'
        'RpYVIFbWVkaWESFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use fetchMediaCharactersRequestDescriptor instead')
const FetchMediaCharactersRequest$json = {
  '1': 'FetchMediaCharactersRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `FetchMediaCharactersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaCharactersRequestDescriptor =
    $convert.base64Decode(
        'ChtGZXRjaE1lZGlhQ2hhcmFjdGVyc1JlcXVlc3QSGQoIbWVkaWFfaWQYASABKAVSB21lZGlhSW'
        'QSEgoEcGFnZRgCIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use fetchMediaCharactersResponseDescriptor instead')
const FetchMediaCharactersResponse$json = {
  '1': 'FetchMediaCharactersResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Media',
      '10': 'media'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaCharactersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaCharactersResponseDescriptor =
    $convert.base64Decode(
        'ChxGZXRjaE1lZGlhQ2hhcmFjdGVyc1Jlc3BvbnNlEiYKBW1lZGlhGAEgASgLMhAuZ29vZGFuaW'
        '1lLk1lZGlhUgVtZWRpYRIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use fetchMediaRecommendationsRequestDescriptor instead')
const FetchMediaRecommendationsRequest$json = {
  '1': 'FetchMediaRecommendationsRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `FetchMediaRecommendationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaRecommendationsRequestDescriptor =
    $convert.base64Decode(
        'CiBGZXRjaE1lZGlhUmVjb21tZW5kYXRpb25zUmVxdWVzdBIZCghtZWRpYV9pZBgBIAEoBVIHbW'
        'VkaWFJZBISCgRwYWdlGAIgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAMgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use fetchMediaRecommendationsResponseDescriptor instead')
const FetchMediaRecommendationsResponse$json = {
  '1': 'FetchMediaRecommendationsResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Media',
      '10': 'media'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaRecommendationsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaRecommendationsResponseDescriptor =
    $convert.base64Decode(
        'CiFGZXRjaE1lZGlhUmVjb21tZW5kYXRpb25zUmVzcG9uc2USJgoFbWVkaWEYASABKAsyEC5nb2'
        '9kYW5pbWUuTWVkaWFSBW1lZGlhEhQKBWVycm9yGAIgASgJUgVlcnJvcg==');

@$core.Deprecated('Use toggleFavouriteAnimeRequestDescriptor instead')
const ToggleFavouriteAnimeRequest$json = {
  '1': 'ToggleFavouriteAnimeRequest',
  '2': [
    {'1': 'anime_id', '3': 1, '4': 1, '5': 5, '10': 'animeId'},
  ],
};

/// Descriptor for `ToggleFavouriteAnimeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteAnimeRequestDescriptor =
    $convert.base64Decode(
        'ChtUb2dnbGVGYXZvdXJpdGVBbmltZVJlcXVlc3QSGQoIYW5pbWVfaWQYASABKAVSB2FuaW1lSW'
        'Q=');

@$core.Deprecated('Use toggleFavouriteAnimeResponseDescriptor instead')
const ToggleFavouriteAnimeResponse$json = {
  '1': 'ToggleFavouriteAnimeResponse',
  '2': [
    {'1': 'anime_id', '3': 1, '4': 1, '5': 5, '10': 'animeId'},
    {'1': 'is_favourite', '3': 2, '4': 1, '5': 8, '10': 'isFavourite'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleFavouriteAnimeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteAnimeResponseDescriptor =
    $convert.base64Decode(
        'ChxUb2dnbGVGYXZvdXJpdGVBbmltZVJlc3BvbnNlEhkKCGFuaW1lX2lkGAEgASgFUgdhbmltZU'
        'lkEiEKDGlzX2Zhdm91cml0ZRgCIAEoCFILaXNGYXZvdXJpdGUSFAoFZXJyb3IYAyABKAlSBWVy'
        'cm9y');

@$core.Deprecated('Use toggleFavouriteMangaRequestDescriptor instead')
const ToggleFavouriteMangaRequest$json = {
  '1': 'ToggleFavouriteMangaRequest',
  '2': [
    {'1': 'manga_id', '3': 1, '4': 1, '5': 5, '10': 'mangaId'},
  ],
};

/// Descriptor for `ToggleFavouriteMangaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteMangaRequestDescriptor =
    $convert.base64Decode(
        'ChtUb2dnbGVGYXZvdXJpdGVNYW5nYVJlcXVlc3QSGQoIbWFuZ2FfaWQYASABKAVSB21hbmdhSW'
        'Q=');

@$core.Deprecated('Use toggleFavouriteMangaResponseDescriptor instead')
const ToggleFavouriteMangaResponse$json = {
  '1': 'ToggleFavouriteMangaResponse',
  '2': [
    {'1': 'manga_id', '3': 1, '4': 1, '5': 5, '10': 'mangaId'},
    {'1': 'is_favourite', '3': 2, '4': 1, '5': 8, '10': 'isFavourite'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleFavouriteMangaResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteMangaResponseDescriptor =
    $convert.base64Decode(
        'ChxUb2dnbGVGYXZvdXJpdGVNYW5nYVJlc3BvbnNlEhkKCG1hbmdhX2lkGAEgASgFUgdtYW5nYU'
        'lkEiEKDGlzX2Zhdm91cml0ZRgCIAEoCFILaXNGYXZvdXJpdGUSFAoFZXJyb3IYAyABKAlSBWVy'
        'cm9y');

@$core.Deprecated('Use toggleActivityLikeRequestDescriptor instead')
const ToggleActivityLikeRequest$json = {
  '1': 'ToggleActivityLikeRequest',
  '2': [
    {'1': 'activity_id', '3': 1, '4': 1, '5': 5, '10': 'activityId'},
  ],
};

/// Descriptor for `ToggleActivityLikeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleActivityLikeRequestDescriptor =
    $convert.base64Decode(
        'ChlUb2dnbGVBY3Rpdml0eUxpa2VSZXF1ZXN0Eh8KC2FjdGl2aXR5X2lkGAEgASgFUgphY3Rpdm'
        'l0eUlk');

@$core.Deprecated('Use toggleActivityLikeResponseDescriptor instead')
const ToggleActivityLikeResponse$json = {
  '1': 'ToggleActivityLikeResponse',
  '2': [
    {'1': 'activity_id', '3': 1, '4': 1, '5': 5, '10': 'activityId'},
    {'1': 'liked_user_ids', '3': 2, '4': 3, '5': 5, '10': 'likedUserIds'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleActivityLikeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleActivityLikeResponseDescriptor =
    $convert.base64Decode(
        'ChpUb2dnbGVBY3Rpdml0eUxpa2VSZXNwb25zZRIfCgthY3Rpdml0eV9pZBgBIAEoBVIKYWN0aX'
        'ZpdHlJZBIkCg5saWtlZF91c2VyX2lkcxgCIAMoBVIMbGlrZWRVc2VySWRzEhQKBWVycm9yGAMg'
        'ASgJUgVlcnJvcg==');

@$core.Deprecated('Use deleteMediaListEntryRequestDescriptor instead')
const DeleteMediaListEntryRequest$json = {
  '1': 'DeleteMediaListEntryRequest',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 5, '10': 'entryId'},
  ],
};

/// Descriptor for `DeleteMediaListEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMediaListEntryRequestDescriptor =
    $convert.base64Decode(
        'ChtEZWxldGVNZWRpYUxpc3RFbnRyeVJlcXVlc3QSGQoIZW50cnlfaWQYASABKAVSB2VudHJ5SW'
        'Q=');

@$core.Deprecated('Use deleteMediaListEntryResponseDescriptor instead')
const DeleteMediaListEntryResponse$json = {
  '1': 'DeleteMediaListEntryResponse',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 5, '10': 'entryId'},
    {'1': 'deleted', '3': 2, '4': 1, '5': 8, '10': 'deleted'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `DeleteMediaListEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMediaListEntryResponseDescriptor =
    $convert.base64Decode(
        'ChxEZWxldGVNZWRpYUxpc3RFbnRyeVJlc3BvbnNlEhkKCGVudHJ5X2lkGAEgASgFUgdlbnRyeU'
        'lkEhgKB2RlbGV0ZWQYAiABKAhSB2RlbGV0ZWQSFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use fetchMediaReviewsRequestDescriptor instead')
const FetchMediaReviewsRequest$json = {
  '1': 'FetchMediaReviewsRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `FetchMediaReviewsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaReviewsRequestDescriptor =
    $convert.base64Decode(
        'ChhGZXRjaE1lZGlhUmV2aWV3c1JlcXVlc3QSGQoIbWVkaWFfaWQYASABKAVSB21lZGlhSWQSEg'
        'oEcGFnZRgCIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use fetchMediaReviewsResponseDescriptor instead')
const FetchMediaReviewsResponse$json = {
  '1': 'FetchMediaReviewsResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Media',
      '10': 'media'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaReviewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaReviewsResponseDescriptor =
    $convert.base64Decode(
        'ChlGZXRjaE1lZGlhUmV2aWV3c1Jlc3BvbnNlEiYKBW1lZGlhGAEgASgLMhAuZ29vZGFuaW1lLk'
        '1lZGlhUgVtZWRpYRIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use rateReviewRequestDescriptor instead')
const RateReviewRequest$json = {
  '1': 'RateReviewRequest',
  '2': [
    {'1': 'review_id', '3': 1, '4': 1, '5': 5, '10': 'reviewId'},
    {
      '1': 'rating',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.goodanime.ReviewUserRating',
      '10': 'rating'
    },
  ],
};

/// Descriptor for `RateReviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rateReviewRequestDescriptor = $convert.base64Decode(
    'ChFSYXRlUmV2aWV3UmVxdWVzdBIbCglyZXZpZXdfaWQYASABKAVSCHJldmlld0lkEjMKBnJhdG'
    'luZxgCIAEoDjIbLmdvb2RhbmltZS5SZXZpZXdVc2VyUmF0aW5nUgZyYXRpbmc=');

@$core.Deprecated('Use rateReviewResponseDescriptor instead')
const RateReviewResponse$json = {
  '1': 'RateReviewResponse',
  '2': [
    {
      '1': 'review',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.ReviewNode',
      '10': 'review'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `RateReviewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rateReviewResponseDescriptor = $convert.base64Decode(
    'ChJSYXRlUmV2aWV3UmVzcG9uc2USLQoGcmV2aWV3GAEgASgLMhUuZ29vZGFuaW1lLlJldmlld0'
    '5vZGVSBnJldmlldxIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use fetchMediaActivitiesRequestDescriptor instead')
const FetchMediaActivitiesRequest$json = {
  '1': 'FetchMediaActivitiesRequest',
  '2': [
    {'1': 'media_id', '3': 1, '4': 1, '5': 5, '10': 'mediaId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `FetchMediaActivitiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaActivitiesRequestDescriptor =
    $convert.base64Decode(
        'ChtGZXRjaE1lZGlhQWN0aXZpdGllc1JlcXVlc3QSGQoIbWVkaWFfaWQYASABKAVSB21lZGlhSW'
        'QSEgoEcGFnZRgCIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use fetchMediaActivitiesResponseDescriptor instead')
const FetchMediaActivitiesResponse$json = {
  '1': 'FetchMediaActivitiesResponse',
  '2': [
    {
      '1': 'page_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {
      '1': 'activities',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.ListActivity',
      '10': 'activities'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaActivitiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaActivitiesResponseDescriptor =
    $convert.base64Decode(
        'ChxGZXRjaE1lZGlhQWN0aXZpdGllc1Jlc3BvbnNlEjAKCXBhZ2VfaW5mbxgBIAEoCzITLmdvb2'
        'RhbmltZS5QYWdlSW5mb1IIcGFnZUluZm8SNwoKYWN0aXZpdGllcxgCIAMoCzIXLmdvb2Rhbmlt'
        'ZS5MaXN0QWN0aXZpdHlSCmFjdGl2aXRpZXMSFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use fetchStudioDetailsRequestDescriptor instead')
const FetchStudioDetailsRequest$json = {
  '1': 'FetchStudioDetailsRequest',
  '2': [
    {'1': 'studio_id', '3': 1, '4': 1, '5': 5, '10': 'studioId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
  ],
};

/// Descriptor for `FetchStudioDetailsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStudioDetailsRequestDescriptor =
    $convert.base64Decode(
        'ChlGZXRjaFN0dWRpb0RldGFpbHNSZXF1ZXN0EhsKCXN0dWRpb19pZBgBIAEoBVIIc3R1ZGlvSW'
        'QSEgoEcGFnZRgCIAEoBVIEcGFnZQ==');

@$core.Deprecated('Use fetchStudioDetailsResponseDescriptor instead')
const FetchStudioDetailsResponse$json = {
  '1': 'FetchStudioDetailsResponse',
  '2': [
    {
      '1': 'studio',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Studio',
      '10': 'studio'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchStudioDetailsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStudioDetailsResponseDescriptor =
    $convert.base64Decode(
        'ChpGZXRjaFN0dWRpb0RldGFpbHNSZXNwb25zZRIpCgZzdHVkaW8YASABKAsyES5nb29kYW5pbW'
        'UuU3R1ZGlvUgZzdHVkaW8SFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use toggleFavouriteStudioRequestDescriptor instead')
const ToggleFavouriteStudioRequest$json = {
  '1': 'ToggleFavouriteStudioRequest',
  '2': [
    {'1': 'studio_id', '3': 1, '4': 1, '5': 5, '10': 'studioId'},
  ],
};

/// Descriptor for `ToggleFavouriteStudioRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteStudioRequestDescriptor =
    $convert.base64Decode(
        'ChxUb2dnbGVGYXZvdXJpdGVTdHVkaW9SZXF1ZXN0EhsKCXN0dWRpb19pZBgBIAEoBVIIc3R1ZG'
        'lvSWQ=');

@$core.Deprecated('Use toggleFavouriteStudioResponseDescriptor instead')
const ToggleFavouriteStudioResponse$json = {
  '1': 'ToggleFavouriteStudioResponse',
  '2': [
    {'1': 'studio_id', '3': 1, '4': 1, '5': 5, '10': 'studioId'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleFavouriteStudioResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteStudioResponseDescriptor =
    $convert.base64Decode(
        'Ch1Ub2dnbGVGYXZvdXJpdGVTdHVkaW9SZXNwb25zZRIbCglzdHVkaW9faWQYASABKAVSCHN0dW'
        'Rpb0lkEhQKBWVycm9yGAIgASgJUgVlcnJvcg==');

@$core.Deprecated('Use fetchStaffDetailsRequestDescriptor instead')
const FetchStaffDetailsRequest$json = {
  '1': 'FetchStaffDetailsRequest',
  '2': [
    {'1': 'staff_id', '3': 1, '4': 1, '5': 5, '10': 'staffId'},
    {
      '1': 'character_media_page',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'characterMediaPage'
    },
    {'1': 'staff_media_page', '3': 3, '4': 1, '5': 5, '10': 'staffMediaPage'},
  ],
};

/// Descriptor for `FetchStaffDetailsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStaffDetailsRequestDescriptor = $convert.base64Decode(
    'ChhGZXRjaFN0YWZmRGV0YWlsc1JlcXVlc3QSGQoIc3RhZmZfaWQYASABKAVSB3N0YWZmSWQSMA'
    'oUY2hhcmFjdGVyX21lZGlhX3BhZ2UYAiABKAVSEmNoYXJhY3Rlck1lZGlhUGFnZRIoChBzdGFm'
    'Zl9tZWRpYV9wYWdlGAMgASgFUg5zdGFmZk1lZGlhUGFnZQ==');

@$core.Deprecated('Use fetchStaffDetailsResponseDescriptor instead')
const FetchStaffDetailsResponse$json = {
  '1': 'FetchStaffDetailsResponse',
  '2': [
    {
      '1': 'staff',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Staff',
      '10': 'staff'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchStaffDetailsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStaffDetailsResponseDescriptor =
    $convert.base64Decode(
        'ChlGZXRjaFN0YWZmRGV0YWlsc1Jlc3BvbnNlEiYKBXN0YWZmGAEgASgLMhAuZ29vZGFuaW1lLl'
        'N0YWZmUgVzdGFmZhIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use toggleFavouriteStaffRequestDescriptor instead')
const ToggleFavouriteStaffRequest$json = {
  '1': 'ToggleFavouriteStaffRequest',
  '2': [
    {'1': 'staff_id', '3': 1, '4': 1, '5': 5, '10': 'staffId'},
  ],
};

/// Descriptor for `ToggleFavouriteStaffRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteStaffRequestDescriptor =
    $convert.base64Decode(
        'ChtUb2dnbGVGYXZvdXJpdGVTdGFmZlJlcXVlc3QSGQoIc3RhZmZfaWQYASABKAVSB3N0YWZmSW'
        'Q=');

@$core.Deprecated('Use toggleFavouriteStaffResponseDescriptor instead')
const ToggleFavouriteStaffResponse$json = {
  '1': 'ToggleFavouriteStaffResponse',
  '2': [
    {'1': 'staff_id', '3': 1, '4': 1, '5': 5, '10': 'staffId'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleFavouriteStaffResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteStaffResponseDescriptor =
    $convert.base64Decode(
        'ChxUb2dnbGVGYXZvdXJpdGVTdGFmZlJlc3BvbnNlEhkKCHN0YWZmX2lkGAEgASgFUgdzdGFmZk'
        'lkEhQKBWVycm9yGAIgASgJUgVlcnJvcg==');

@$core.Deprecated('Use fetchTaxonomyResponseDescriptor instead')
const FetchTaxonomyResponse$json = {
  '1': 'FetchTaxonomyResponse',
  '2': [
    {'1': 'genres', '3': 1, '4': 3, '5': 9, '10': 'genres'},
    {
      '1': 'tags',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaTag',
      '10': 'tags'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchTaxonomyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchTaxonomyResponseDescriptor = $convert.base64Decode(
    'ChVGZXRjaFRheG9ub215UmVzcG9uc2USFgoGZ2VucmVzGAEgAygJUgZnZW5yZXMSJwoEdGFncx'
    'gCIAMoCzITLmdvb2RhbmltZS5NZWRpYVRhZ1IEdGFncxIUCgVlcnJvchgDIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use fetchMediaSearchRequestDescriptor instead')
const FetchMediaSearchRequest$json = {
  '1': 'FetchMediaSearchRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'query', '17': true},
    {'1': 'sort', '3': 3, '4': 3, '5': 9, '10': 'sort'},
    {'1': 'type', '3': 4, '4': 1, '5': 9, '9': 1, '10': 'type', '17': true},
    {'1': 'format', '3': 5, '4': 1, '5': 9, '9': 2, '10': 'format', '17': true},
    {
      '1': 'format_not',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 3,
      '10': 'formatNot',
      '17': true
    },
    {'1': 'format_in', '3': 7, '4': 3, '5': 9, '10': 'formatIn'},
    {'1': 'format_not_in', '3': 8, '4': 3, '5': 9, '10': 'formatNotIn'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '9': 4, '10': 'status', '17': true},
    {
      '1': 'on_list',
      '3': 10,
      '4': 1,
      '5': 8,
      '9': 5,
      '10': 'onList',
      '17': true
    },
    {
      '1': 'min_average_score',
      '3': 11,
      '4': 1,
      '5': 5,
      '9': 6,
      '10': 'minAverageScore',
      '17': true
    },
    {
      '1': 'max_average_score',
      '3': 12,
      '4': 1,
      '5': 5,
      '9': 7,
      '10': 'maxAverageScore',
      '17': true
    },
    {
      '1': 'average_score',
      '3': 13,
      '4': 1,
      '5': 5,
      '9': 8,
      '10': 'averageScore',
      '17': true
    },
    {
      '1': 'season',
      '3': 14,
      '4': 1,
      '5': 9,
      '9': 9,
      '10': 'season',
      '17': true
    },
    {
      '1': 'start_date',
      '3': 15,
      '4': 1,
      '5': 5,
      '9': 10,
      '10': 'startDate',
      '17': true
    },
    {
      '1': 'min_start_date',
      '3': 16,
      '4': 1,
      '5': 5,
      '9': 11,
      '10': 'minStartDate',
      '17': true
    },
    {
      '1': 'max_start_date',
      '3': 17,
      '4': 1,
      '5': 5,
      '9': 12,
      '10': 'maxStartDate',
      '17': true
    },
    {
      '1': 'episodes',
      '3': 18,
      '4': 1,
      '5': 5,
      '9': 13,
      '10': 'episodes',
      '17': true
    },
    {
      '1': 'min_episodes',
      '3': 19,
      '4': 1,
      '5': 5,
      '9': 14,
      '10': 'minEpisodes',
      '17': true
    },
    {
      '1': 'max_episodes',
      '3': 20,
      '4': 1,
      '5': 5,
      '9': 15,
      '10': 'maxEpisodes',
      '17': true
    },
    {
      '1': 'duration',
      '3': 21,
      '4': 1,
      '5': 5,
      '9': 16,
      '10': 'duration',
      '17': true
    },
    {
      '1': 'min_duration',
      '3': 22,
      '4': 1,
      '5': 5,
      '9': 17,
      '10': 'minDuration',
      '17': true
    },
    {
      '1': 'max_duration',
      '3': 23,
      '4': 1,
      '5': 5,
      '9': 18,
      '10': 'maxDuration',
      '17': true
    },
    {
      '1': 'chapters',
      '3': 24,
      '4': 1,
      '5': 5,
      '9': 19,
      '10': 'chapters',
      '17': true
    },
    {
      '1': 'min_chapters',
      '3': 25,
      '4': 1,
      '5': 5,
      '9': 20,
      '10': 'minChapters',
      '17': true
    },
    {
      '1': 'max_chapters',
      '3': 26,
      '4': 1,
      '5': 5,
      '9': 21,
      '10': 'maxChapters',
      '17': true
    },
    {
      '1': 'volumes',
      '3': 27,
      '4': 1,
      '5': 5,
      '9': 22,
      '10': 'volumes',
      '17': true
    },
    {
      '1': 'min_volumes',
      '3': 28,
      '4': 1,
      '5': 5,
      '9': 23,
      '10': 'minVolumes',
      '17': true
    },
    {
      '1': 'max_volumes',
      '3': 29,
      '4': 1,
      '5': 5,
      '9': 24,
      '10': 'maxVolumes',
      '17': true
    },
    {
      '1': 'is_adult',
      '3': 30,
      '4': 1,
      '5': 8,
      '9': 25,
      '10': 'isAdult',
      '17': true
    },
    {'1': 'genre_in', '3': 31, '4': 3, '5': 9, '10': 'genreIn'},
    {'1': 'genre_not_in', '3': 32, '4': 3, '5': 9, '10': 'genreNotIn'},
    {'1': 'tag_in', '3': 33, '4': 3, '5': 9, '10': 'tagIn'},
    {'1': 'tag_not_in', '3': 34, '4': 3, '5': 9, '10': 'tagNotIn'},
    {
      '1': 'minimum_tag_rank',
      '3': 35,
      '4': 1,
      '5': 5,
      '9': 26,
      '10': 'minimumTagRank',
      '17': true
    },
  ],
  '8': [
    {'1': '_query'},
    {'1': '_type'},
    {'1': '_format'},
    {'1': '_format_not'},
    {'1': '_status'},
    {'1': '_on_list'},
    {'1': '_min_average_score'},
    {'1': '_max_average_score'},
    {'1': '_average_score'},
    {'1': '_season'},
    {'1': '_start_date'},
    {'1': '_min_start_date'},
    {'1': '_max_start_date'},
    {'1': '_episodes'},
    {'1': '_min_episodes'},
    {'1': '_max_episodes'},
    {'1': '_duration'},
    {'1': '_min_duration'},
    {'1': '_max_duration'},
    {'1': '_chapters'},
    {'1': '_min_chapters'},
    {'1': '_max_chapters'},
    {'1': '_volumes'},
    {'1': '_min_volumes'},
    {'1': '_max_volumes'},
    {'1': '_is_adult'},
    {'1': '_minimum_tag_rank'},
  ],
};

/// Descriptor for `FetchMediaSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaSearchRequestDescriptor = $convert.base64Decode(
    'ChdGZXRjaE1lZGlhU2VhcmNoUmVxdWVzdBISCgRwYWdlGAEgASgFUgRwYWdlEhkKBXF1ZXJ5GA'
    'IgASgJSABSBXF1ZXJ5iAEBEhIKBHNvcnQYAyADKAlSBHNvcnQSFwoEdHlwZRgEIAEoCUgBUgR0'
    'eXBliAEBEhsKBmZvcm1hdBgFIAEoCUgCUgZmb3JtYXSIAQESIgoKZm9ybWF0X25vdBgGIAEoCU'
    'gDUglmb3JtYXROb3SIAQESGwoJZm9ybWF0X2luGAcgAygJUghmb3JtYXRJbhIiCg1mb3JtYXRf'
    'bm90X2luGAggAygJUgtmb3JtYXROb3RJbhIbCgZzdGF0dXMYCSABKAlIBFIGc3RhdHVziAEBEh'
    'wKB29uX2xpc3QYCiABKAhIBVIGb25MaXN0iAEBEi8KEW1pbl9hdmVyYWdlX3Njb3JlGAsgASgF'
    'SAZSD21pbkF2ZXJhZ2VTY29yZYgBARIvChFtYXhfYXZlcmFnZV9zY29yZRgMIAEoBUgHUg9tYX'
    'hBdmVyYWdlU2NvcmWIAQESKAoNYXZlcmFnZV9zY29yZRgNIAEoBUgIUgxhdmVyYWdlU2NvcmWI'
    'AQESGwoGc2Vhc29uGA4gASgJSAlSBnNlYXNvbogBARIiCgpzdGFydF9kYXRlGA8gASgFSApSCX'
    'N0YXJ0RGF0ZYgBARIpCg5taW5fc3RhcnRfZGF0ZRgQIAEoBUgLUgxtaW5TdGFydERhdGWIAQES'
    'KQoObWF4X3N0YXJ0X2RhdGUYESABKAVIDFIMbWF4U3RhcnREYXRliAEBEh8KCGVwaXNvZGVzGB'
    'IgASgFSA1SCGVwaXNvZGVziAEBEiYKDG1pbl9lcGlzb2RlcxgTIAEoBUgOUgttaW5FcGlzb2Rl'
    'c4gBARImCgxtYXhfZXBpc29kZXMYFCABKAVID1ILbWF4RXBpc29kZXOIAQESHwoIZHVyYXRpb2'
    '4YFSABKAVIEFIIZHVyYXRpb26IAQESJgoMbWluX2R1cmF0aW9uGBYgASgFSBFSC21pbkR1cmF0'
    'aW9uiAEBEiYKDG1heF9kdXJhdGlvbhgXIAEoBUgSUgttYXhEdXJhdGlvbogBARIfCghjaGFwdG'
    'VycxgYIAEoBUgTUghjaGFwdGVyc4gBARImCgxtaW5fY2hhcHRlcnMYGSABKAVIFFILbWluQ2hh'
    'cHRlcnOIAQESJgoMbWF4X2NoYXB0ZXJzGBogASgFSBVSC21heENoYXB0ZXJziAEBEh0KB3ZvbH'
    'VtZXMYGyABKAVIFlIHdm9sdW1lc4gBARIkCgttaW5fdm9sdW1lcxgcIAEoBUgXUgptaW5Wb2x1'
    'bWVziAEBEiQKC21heF92b2x1bWVzGB0gASgFSBhSCm1heFZvbHVtZXOIAQESHgoIaXNfYWR1bH'
    'QYHiABKAhIGVIHaXNBZHVsdIgBARIZCghnZW5yZV9pbhgfIAMoCVIHZ2VucmVJbhIgCgxnZW5y'
    'ZV9ub3RfaW4YICADKAlSCmdlbnJlTm90SW4SFQoGdGFnX2luGCEgAygJUgV0YWdJbhIcCgp0YW'
    'dfbm90X2luGCIgAygJUgh0YWdOb3RJbhItChBtaW5pbXVtX3RhZ19yYW5rGCMgASgFSBpSDm1p'
    'bmltdW1UYWdSYW5riAEBQggKBl9xdWVyeUIHCgVfdHlwZUIJCgdfZm9ybWF0Qg0KC19mb3JtYX'
    'Rfbm90QgkKB19zdGF0dXNCCgoIX29uX2xpc3RCFAoSX21pbl9hdmVyYWdlX3Njb3JlQhQKEl9t'
    'YXhfYXZlcmFnZV9zY29yZUIQCg5fYXZlcmFnZV9zY29yZUIJCgdfc2Vhc29uQg0KC19zdGFydF'
    '9kYXRlQhEKD19taW5fc3RhcnRfZGF0ZUIRCg9fbWF4X3N0YXJ0X2RhdGVCCwoJX2VwaXNvZGVz'
    'Qg8KDV9taW5fZXBpc29kZXNCDwoNX21heF9lcGlzb2Rlc0ILCglfZHVyYXRpb25CDwoNX21pbl'
    '9kdXJhdGlvbkIPCg1fbWF4X2R1cmF0aW9uQgsKCV9jaGFwdGVyc0IPCg1fbWluX2NoYXB0ZXJz'
    'Qg8KDV9tYXhfY2hhcHRlcnNCCgoIX3ZvbHVtZXNCDgoMX21pbl92b2x1bWVzQg4KDF9tYXhfdm'
    '9sdW1lc0ILCglfaXNfYWR1bHRCEwoRX21pbmltdW1fdGFnX3Jhbms=');

@$core.Deprecated('Use fetchMediaSearchResponseDescriptor instead')
const FetchMediaSearchResponse$json = {
  '1': 'FetchMediaSearchResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'media'
    },
    {
      '1': 'page_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchMediaSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchMediaSearchResponseDescriptor = $convert.base64Decode(
    'ChhGZXRjaE1lZGlhU2VhcmNoUmVzcG9uc2USKQoFbWVkaWEYASADKAsyEy5nb29kYW5pbWUuTW'
    'VkaWFNaW5SBW1lZGlhEjAKCXBhZ2VfaW5mbxgCIAEoCzITLmdvb2RhbmltZS5QYWdlSW5mb1II'
    'cGFnZUluZm8SFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use fetchStudioSearchRequestDescriptor instead')
const FetchStudioSearchRequest$json = {
  '1': 'FetchStudioSearchRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'query', '17': true},
    {'1': 'sort', '3': 3, '4': 3, '5': 9, '10': 'sort'},
  ],
  '8': [
    {'1': '_query'},
  ],
};

/// Descriptor for `FetchStudioSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStudioSearchRequestDescriptor =
    $convert.base64Decode(
        'ChhGZXRjaFN0dWRpb1NlYXJjaFJlcXVlc3QSEgoEcGFnZRgBIAEoBVIEcGFnZRIZCgVxdWVyeR'
        'gCIAEoCUgAUgVxdWVyeYgBARISCgRzb3J0GAMgAygJUgRzb3J0QggKBl9xdWVyeQ==');

@$core.Deprecated('Use fetchStudioSearchResponseDescriptor instead')
const FetchStudioSearchResponse$json = {
  '1': 'FetchStudioSearchResponse',
  '2': [
    {
      '1': 'studios',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.Studio',
      '10': 'studios'
    },
    {
      '1': 'page_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchStudioSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStudioSearchResponseDescriptor = $convert.base64Decode(
    'ChlGZXRjaFN0dWRpb1NlYXJjaFJlc3BvbnNlEisKB3N0dWRpb3MYASADKAsyES5nb29kYW5pbW'
    'UuU3R1ZGlvUgdzdHVkaW9zEjAKCXBhZ2VfaW5mbxgCIAEoCzITLmdvb2RhbmltZS5QYWdlSW5m'
    'b1IIcGFnZUluZm8SFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use fetchCharacterDetailsRequestDescriptor instead')
const FetchCharacterDetailsRequest$json = {
  '1': 'FetchCharacterDetailsRequest',
  '2': [
    {'1': 'character_id', '3': 1, '4': 1, '5': 5, '10': 'characterId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
  ],
};

/// Descriptor for `FetchCharacterDetailsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchCharacterDetailsRequestDescriptor =
    $convert.base64Decode(
        'ChxGZXRjaENoYXJhY3RlckRldGFpbHNSZXF1ZXN0EiEKDGNoYXJhY3Rlcl9pZBgBIAEoBVILY2'
        'hhcmFjdGVySWQSEgoEcGFnZRgCIAEoBVIEcGFnZQ==');

@$core.Deprecated('Use fetchCharacterDetailsResponseDescriptor instead')
const FetchCharacterDetailsResponse$json = {
  '1': 'FetchCharacterDetailsResponse',
  '2': [
    {
      '1': 'character',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.Character',
      '10': 'character'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchCharacterDetailsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchCharacterDetailsResponseDescriptor =
    $convert.base64Decode(
        'Ch1GZXRjaENoYXJhY3RlckRldGFpbHNSZXNwb25zZRIyCgljaGFyYWN0ZXIYASABKAsyFC5nb2'
        '9kYW5pbWUuQ2hhcmFjdGVyUgljaGFyYWN0ZXISFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use toggleFavouriteCharacterRequestDescriptor instead')
const ToggleFavouriteCharacterRequest$json = {
  '1': 'ToggleFavouriteCharacterRequest',
  '2': [
    {'1': 'character_id', '3': 1, '4': 1, '5': 5, '10': 'characterId'},
  ],
};

/// Descriptor for `ToggleFavouriteCharacterRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteCharacterRequestDescriptor =
    $convert.base64Decode(
        'Ch9Ub2dnbGVGYXZvdXJpdGVDaGFyYWN0ZXJSZXF1ZXN0EiEKDGNoYXJhY3Rlcl9pZBgBIAEoBV'
        'ILY2hhcmFjdGVySWQ=');

@$core.Deprecated('Use toggleFavouriteCharacterResponseDescriptor instead')
const ToggleFavouriteCharacterResponse$json = {
  '1': 'ToggleFavouriteCharacterResponse',
  '2': [
    {'1': 'character_id', '3': 1, '4': 1, '5': 5, '10': 'characterId'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleFavouriteCharacterResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavouriteCharacterResponseDescriptor =
    $convert.base64Decode(
        'CiBUb2dnbGVGYXZvdXJpdGVDaGFyYWN0ZXJSZXNwb25zZRIhCgxjaGFyYWN0ZXJfaWQYASABKA'
        'VSC2NoYXJhY3RlcklkEhQKBWVycm9yGAIgASgJUgVlcnJvcg==');

@$core.Deprecated('Use fetchCharacterSearchRequestDescriptor instead')
const FetchCharacterSearchRequest$json = {
  '1': 'FetchCharacterSearchRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'query', '17': true},
    {'1': 'sort', '3': 3, '4': 3, '5': 9, '10': 'sort'},
    {
      '1': 'is_birthday',
      '3': 4,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'isBirthday',
      '17': true
    },
  ],
  '8': [
    {'1': '_query'},
    {'1': '_is_birthday'},
  ],
};

/// Descriptor for `FetchCharacterSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchCharacterSearchRequestDescriptor =
    $convert.base64Decode(
        'ChtGZXRjaENoYXJhY3RlclNlYXJjaFJlcXVlc3QSEgoEcGFnZRgBIAEoBVIEcGFnZRIZCgVxdW'
        'VyeRgCIAEoCUgAUgVxdWVyeYgBARISCgRzb3J0GAMgAygJUgRzb3J0EiQKC2lzX2JpcnRoZGF5'
        'GAQgASgISAFSCmlzQmlydGhkYXmIAQFCCAoGX3F1ZXJ5Qg4KDF9pc19iaXJ0aGRheQ==');

@$core.Deprecated('Use fetchCharacterSearchResponseDescriptor instead')
const FetchCharacterSearchResponse$json = {
  '1': 'FetchCharacterSearchResponse',
  '2': [
    {
      '1': 'characters',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.Character',
      '10': 'characters'
    },
    {
      '1': 'page_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchCharacterSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchCharacterSearchResponseDescriptor =
    $convert.base64Decode(
        'ChxGZXRjaENoYXJhY3RlclNlYXJjaFJlc3BvbnNlEjQKCmNoYXJhY3RlcnMYASADKAsyFC5nb2'
        '9kYW5pbWUuQ2hhcmFjdGVyUgpjaGFyYWN0ZXJzEjAKCXBhZ2VfaW5mbxgCIAEoCzITLmdvb2Rh'
        'bmltZS5QYWdlSW5mb1IIcGFnZUluZm8SFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use fetchStaffSearchRequestDescriptor instead')
const FetchStaffSearchRequest$json = {
  '1': 'FetchStaffSearchRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'query', '17': true},
    {'1': 'sort', '3': 3, '4': 3, '5': 9, '10': 'sort'},
    {
      '1': 'is_birthday',
      '3': 4,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'isBirthday',
      '17': true
    },
  ],
  '8': [
    {'1': '_query'},
    {'1': '_is_birthday'},
  ],
};

/// Descriptor for `FetchStaffSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStaffSearchRequestDescriptor = $convert.base64Decode(
    'ChdGZXRjaFN0YWZmU2VhcmNoUmVxdWVzdBISCgRwYWdlGAEgASgFUgRwYWdlEhkKBXF1ZXJ5GA'
    'IgASgJSABSBXF1ZXJ5iAEBEhIKBHNvcnQYAyADKAlSBHNvcnQSJAoLaXNfYmlydGhkYXkYBCAB'
    'KAhIAVIKaXNCaXJ0aGRheYgBAUIICgZfcXVlcnlCDgoMX2lzX2JpcnRoZGF5');

@$core.Deprecated('Use fetchStaffSearchResponseDescriptor instead')
const FetchStaffSearchResponse$json = {
  '1': 'FetchStaffSearchResponse',
  '2': [
    {
      '1': 'staff',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.Staff',
      '10': 'staff'
    },
    {
      '1': 'page_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchStaffSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchStaffSearchResponseDescriptor = $convert.base64Decode(
    'ChhGZXRjaFN0YWZmU2VhcmNoUmVzcG9uc2USJgoFc3RhZmYYASADKAsyEC5nb29kYW5pbWUuU3'
    'RhZmZSBXN0YWZmEjAKCXBhZ2VfaW5mbxgCIAEoCzITLmdvb2RhbmltZS5QYWdlSW5mb1IIcGFn'
    'ZUluZm8SFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use fetchUserSearchRequestDescriptor instead')
const FetchUserSearchRequest$json = {
  '1': 'FetchUserSearchRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'query', '17': true},
    {'1': 'sort', '3': 3, '4': 3, '5': 9, '10': 'sort'},
  ],
  '8': [
    {'1': '_query'},
  ],
};

/// Descriptor for `FetchUserSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchUserSearchRequestDescriptor =
    $convert.base64Decode(
        'ChZGZXRjaFVzZXJTZWFyY2hSZXF1ZXN0EhIKBHBhZ2UYASABKAVSBHBhZ2USGQoFcXVlcnkYAi'
        'ABKAlIAFIFcXVlcnmIAQESEgoEc29ydBgDIAMoCVIEc29ydEIICgZfcXVlcnk=');

@$core.Deprecated('Use fetchUserSearchResponseDescriptor instead')
const FetchUserSearchResponse$json = {
  '1': 'FetchUserSearchResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.SocialUser',
      '10': 'users'
    },
    {
      '1': 'page_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `FetchUserSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchUserSearchResponseDescriptor = $convert.base64Decode(
    'ChdGZXRjaFVzZXJTZWFyY2hSZXNwb25zZRIrCgV1c2VycxgBIAMoCzIVLmdvb2RhbmltZS5Tb2'
    'NpYWxVc2VyUgV1c2VycxIwCglwYWdlX2luZm8YAiABKAsyEy5nb29kYW5pbWUuUGFnZUluZm9S'
    'CHBhZ2VJbmZvEhQKBWVycm9yGAMgASgJUgVlcnJvcg==');

@$core.Deprecated('Use updateCustomListsRequestDescriptor instead')
const UpdateCustomListsRequest$json = {
  '1': 'UpdateCustomListsRequest',
  '2': [
    {'1': 'media_type', '3': 1, '4': 1, '5': 9, '10': 'mediaType'},
    {'1': 'custom_lists', '3': 2, '4': 3, '5': 9, '10': 'customLists'},
  ],
};

/// Descriptor for `UpdateCustomListsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateCustomListsRequestDescriptor =
    $convert.base64Decode(
        'ChhVcGRhdGVDdXN0b21MaXN0c1JlcXVlc3QSHQoKbWVkaWFfdHlwZRgBIAEoCVIJbWVkaWFUeX'
        'BlEiEKDGN1c3RvbV9saXN0cxgCIAMoCVILY3VzdG9tTGlzdHM=');

@$core.Deprecated('Use updateCustomListsResponseDescriptor instead')
const UpdateCustomListsResponse$json = {
  '1': 'UpdateCustomListsResponse',
  '2': [
    {'1': 'error', '3': 1, '4': 1, '5': 9, '10': 'error'},
    {
      '1': 'anime_custom_lists',
      '3': 2,
      '4': 3,
      '5': 9,
      '10': 'animeCustomLists'
    },
    {
      '1': 'manga_custom_lists',
      '3': 3,
      '4': 3,
      '5': 9,
      '10': 'mangaCustomLists'
    },
  ],
};

/// Descriptor for `UpdateCustomListsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateCustomListsResponseDescriptor = $convert.base64Decode(
    'ChlVcGRhdGVDdXN0b21MaXN0c1Jlc3BvbnNlEhQKBWVycm9yGAEgASgJUgVlcnJvchIsChJhbm'
    'ltZV9jdXN0b21fbGlzdHMYAiADKAlSEGFuaW1lQ3VzdG9tTGlzdHMSLAoSbWFuZ2FfY3VzdG9t'
    'X2xpc3RzGAMgAygJUhBtYW5nYUN1c3RvbUxpc3Rz');

@$core.Deprecated('Use getUserProfileRequestDescriptor instead')
const GetUserProfileRequest$json = {
  '1': 'GetUserProfileRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `GetUserProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileRequestDescriptor = $convert.base64Decode(
    'ChVHZXRVc2VyUHJvZmlsZVJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoBVIGdXNlcklkEhoKCHVzZX'
    'JuYW1lGAIgASgJUgh1c2VybmFtZQ==');

@$core.Deprecated('Use getUserProfileResponseDescriptor instead')
const GetUserProfileResponse$json = {
  '1': 'GetUserProfileResponse',
  '2': [
    {
      '1': 'profile',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserProfile',
      '10': 'profile'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetUserProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserProfileResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRVc2VyUHJvZmlsZVJlc3BvbnNlEjAKB3Byb2ZpbGUYASABKAsyFi5nb29kYW5pbWUuVX'
        'NlclByb2ZpbGVSB3Byb2ZpbGUSFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use toggleFollowRequestDescriptor instead')
const ToggleFollowRequest$json = {
  '1': 'ToggleFollowRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
  ],
};

/// Descriptor for `ToggleFollowRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFollowRequestDescriptor =
    $convert.base64Decode(
        'ChNUb2dnbGVGb2xsb3dSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAVSBnVzZXJJZA==');

@$core.Deprecated('Use toggleFollowResponseDescriptor instead')
const ToggleFollowResponse$json = {
  '1': 'ToggleFollowResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'is_following', '3': 2, '4': 1, '5': 8, '10': 'isFollowing'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleFollowResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFollowResponseDescriptor = $convert.base64Decode(
    'ChRUb2dnbGVGb2xsb3dSZXNwb25zZRIXCgd1c2VyX2lkGAEgASgFUgZ1c2VySWQSIQoMaXNfZm'
    '9sbG93aW5nGAIgASgIUgtpc0ZvbGxvd2luZxIUCgVlcnJvchgDIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use getUserActivitiesRequestDescriptor instead')
const GetUserActivitiesRequest$json = {
  '1': 'GetUserActivitiesRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'type_in', '3': 4, '4': 3, '5': 9, '10': 'typeIn'},
  ],
};

/// Descriptor for `GetUserActivitiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserActivitiesRequestDescriptor = $convert.base64Decode(
    'ChhHZXRVc2VyQWN0aXZpdGllc1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoBVIGdXNlcklkEhIKBH'
    'BhZ2UYAiABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYAyABKAVSB3BlclBhZ2USFwoHdHlwZV9pbhgE'
    'IAMoCVIGdHlwZUlu');

@$core.Deprecated('Use getUserActivitiesResponseDescriptor instead')
const GetUserActivitiesResponse$json = {
  '1': 'GetUserActivitiesResponse',
  '2': [
    {
      '1': 'page_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {
      '1': 'activities',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.UserActivity',
      '10': 'activities'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetUserActivitiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserActivitiesResponseDescriptor = $convert.base64Decode(
    'ChlHZXRVc2VyQWN0aXZpdGllc1Jlc3BvbnNlEjAKCXBhZ2VfaW5mbxgBIAEoCzITLmdvb2Rhbm'
    'ltZS5QYWdlSW5mb1IIcGFnZUluZm8SNwoKYWN0aXZpdGllcxgCIAMoCzIXLmdvb2RhbmltZS5V'
    'c2VyQWN0aXZpdHlSCmFjdGl2aXRpZXMSFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use resolveAnilistPreviewsRequestDescriptor instead')
const ResolveAnilistPreviewsRequest$json = {
  '1': 'ResolveAnilistPreviewsRequest',
  '2': [
    {'1': 'media_ids', '3': 1, '4': 3, '5': 5, '10': 'mediaIds'},
    {'1': 'character_ids', '3': 2, '4': 3, '5': 5, '10': 'characterIds'},
    {'1': 'staff_ids', '3': 3, '4': 3, '5': 5, '10': 'staffIds'},
    {'1': 'studio_ids', '3': 4, '4': 3, '5': 5, '10': 'studioIds'},
    {'1': 'user_ids', '3': 5, '4': 3, '5': 5, '10': 'userIds'},
    {'1': 'usernames', '3': 6, '4': 3, '5': 9, '10': 'usernames'},
  ],
};

/// Descriptor for `ResolveAnilistPreviewsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveAnilistPreviewsRequestDescriptor = $convert.base64Decode(
    'Ch1SZXNvbHZlQW5pbGlzdFByZXZpZXdzUmVxdWVzdBIbCgltZWRpYV9pZHMYASADKAVSCG1lZG'
    'lhSWRzEiMKDWNoYXJhY3Rlcl9pZHMYAiADKAVSDGNoYXJhY3RlcklkcxIbCglzdGFmZl9pZHMY'
    'AyADKAVSCHN0YWZmSWRzEh0KCnN0dWRpb19pZHMYBCADKAVSCXN0dWRpb0lkcxIZCgh1c2VyX2'
    'lkcxgFIAMoBVIHdXNlcklkcxIcCgl1c2VybmFtZXMYBiADKAlSCXVzZXJuYW1lcw==');

@$core.Deprecated('Use resolveAnilistPreviewsResponseDescriptor instead')
const ResolveAnilistPreviewsResponse$json = {
  '1': 'ResolveAnilistPreviewsResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'media'
    },
    {
      '1': 'characters',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.Character',
      '10': 'characters'
    },
    {
      '1': 'staff',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.goodanime.Staff',
      '10': 'staff'
    },
    {
      '1': 'studios',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.goodanime.Studio',
      '10': 'studios'
    },
    {
      '1': 'users',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.goodanime.UserProfile',
      '10': 'users'
    },
    {'1': 'error', '3': 6, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ResolveAnilistPreviewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveAnilistPreviewsResponseDescriptor = $convert.base64Decode(
    'Ch5SZXNvbHZlQW5pbGlzdFByZXZpZXdzUmVzcG9uc2USKQoFbWVkaWEYASADKAsyEy5nb29kYW'
    '5pbWUuTWVkaWFNaW5SBW1lZGlhEjQKCmNoYXJhY3RlcnMYAiADKAsyFC5nb29kYW5pbWUuQ2hh'
    'cmFjdGVyUgpjaGFyYWN0ZXJzEiYKBXN0YWZmGAMgAygLMhAuZ29vZGFuaW1lLlN0YWZmUgVzdG'
    'FmZhIrCgdzdHVkaW9zGAQgAygLMhEuZ29vZGFuaW1lLlN0dWRpb1IHc3R1ZGlvcxIsCgV1c2Vy'
    'cxgFIAMoCzIWLmdvb2RhbmltZS5Vc2VyUHJvZmlsZVIFdXNlcnMSFAoFZXJyb3IYBiABKAlSBW'
    'Vycm9y');

@$core.Deprecated('Use getUserFavouritesRequestDescriptor instead')
const GetUserFavouritesRequest$json = {
  '1': 'GetUserFavouritesRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetUserFavouritesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserFavouritesRequestDescriptor = $convert.base64Decode(
    'ChhHZXRVc2VyRmF2b3VyaXRlc1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoBVIGdXNlcklkEhoKCG'
    'NhdGVnb3J5GAIgASgJUghjYXRlZ29yeRISCgRwYWdlGAMgASgFUgRwYWdlEhkKCHBlcl9wYWdl'
    'GAQgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use getUserFavouritesResponseDescriptor instead')
const GetUserFavouritesResponse$json = {
  '1': 'GetUserFavouritesResponse',
  '2': [
    {
      '1': 'favourites',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserFavourites',
      '10': 'favourites'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetUserFavouritesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserFavouritesResponseDescriptor =
    $convert.base64Decode(
        'ChlHZXRVc2VyRmF2b3VyaXRlc1Jlc3BvbnNlEjkKCmZhdm91cml0ZXMYASABKAsyGS5nb29kYW'
        '5pbWUuVXNlckZhdm91cml0ZXNSCmZhdm91cml0ZXMSFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use getUserSocialRequestDescriptor instead')
const GetUserSocialRequest$json = {
  '1': 'GetUserSocialRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'is_followers', '3': 2, '4': 1, '5': 8, '10': 'isFollowers'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetUserSocialRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserSocialRequestDescriptor = $convert.base64Decode(
    'ChRHZXRVc2VyU29jaWFsUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgFUgZ1c2VySWQSIQoMaXNfZm'
    '9sbG93ZXJzGAIgASgIUgtpc0ZvbGxvd2VycxISCgRwYWdlGAMgASgFUgRwYWdlEhkKCHBlcl9w'
    'YWdlGAQgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use getUserSocialResponseDescriptor instead')
const GetUserSocialResponse$json = {
  '1': 'GetUserSocialResponse',
  '2': [
    {
      '1': 'page_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {
      '1': 'users',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.goodanime.SocialUser',
      '10': 'users'
    },
    {'1': 'error', '3': 4, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetUserSocialResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserSocialResponseDescriptor = $convert.base64Decode(
    'ChVHZXRVc2VyU29jaWFsUmVzcG9uc2USMAoJcGFnZV9pbmZvGAEgASgLMhMuZ29vZGFuaW1lLl'
    'BhZ2VJbmZvUghwYWdlSW5mbxIUCgV0b3RhbBgCIAEoBVIFdG90YWwSKwoFdXNlcnMYAyADKAsy'
    'FS5nb29kYW5pbWUuU29jaWFsVXNlclIFdXNlcnMSFAoFZXJyb3IYBCABKAlSBWVycm9y');

@$core.Deprecated('Use getUserStatisticsRequestDescriptor instead')
const GetUserStatisticsRequest$json = {
  '1': 'GetUserStatisticsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
  ],
};

/// Descriptor for `GetUserStatisticsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserStatisticsRequestDescriptor =
    $convert.base64Decode(
        'ChhHZXRVc2VyU3RhdGlzdGljc1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoBVIGdXNlcklk');

@$core.Deprecated('Use getUserStatisticsResponseDescriptor instead')
const GetUserStatisticsResponse$json = {
  '1': 'GetUserStatisticsResponse',
  '2': [
    {
      '1': 'statistics',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserStatistics',
      '10': 'statistics'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetUserStatisticsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserStatisticsResponseDescriptor =
    $convert.base64Decode(
        'ChlHZXRVc2VyU3RhdGlzdGljc1Jlc3BvbnNlEjkKCnN0YXRpc3RpY3MYASABKAsyGS5nb29kYW'
        '5pbWUuVXNlclN0YXRpc3RpY3NSCnN0YXRpc3RpY3MSFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use getActivityByIdRequestDescriptor instead')
const GetActivityByIdRequest$json = {
  '1': 'GetActivityByIdRequest',
  '2': [
    {'1': 'activity_id', '3': 1, '4': 1, '5': 5, '10': 'activityId'},
  ],
};

/// Descriptor for `GetActivityByIdRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getActivityByIdRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRBY3Rpdml0eUJ5SWRSZXF1ZXN0Eh8KC2FjdGl2aXR5X2lkGAEgASgFUgphY3Rpdml0eU'
        'lk');

@$core.Deprecated('Use getActivityByIdResponseDescriptor instead')
const GetActivityByIdResponse$json = {
  '1': 'GetActivityByIdResponse',
  '2': [
    {
      '1': 'activity',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserActivity',
      '10': 'activity'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetActivityByIdResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getActivityByIdResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRBY3Rpdml0eUJ5SWRSZXNwb25zZRIzCghhY3Rpdml0eRgBIAEoCzIXLmdvb2RhbmltZS'
        '5Vc2VyQWN0aXZpdHlSCGFjdGl2aXR5EhQKBWVycm9yGAIgASgJUgVlcnJvcg==');

@$core.Deprecated('Use getActivityRepliesRequestDescriptor instead')
const GetActivityRepliesRequest$json = {
  '1': 'GetActivityRepliesRequest',
  '2': [
    {'1': 'activity_id', '3': 1, '4': 1, '5': 5, '10': 'activityId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetActivityRepliesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getActivityRepliesRequestDescriptor =
    $convert.base64Decode(
        'ChlHZXRBY3Rpdml0eVJlcGxpZXNSZXF1ZXN0Eh8KC2FjdGl2aXR5X2lkGAEgASgFUgphY3Rpdm'
        'l0eUlkEhIKBHBhZ2UYAiABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYAyABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use getActivityRepliesResponseDescriptor instead')
const GetActivityRepliesResponse$json = {
  '1': 'GetActivityRepliesResponse',
  '2': [
    {
      '1': 'page_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {
      '1': 'replies',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.goodanime.ActivityReply',
      '10': 'replies'
    },
    {'1': 'error', '3': 4, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetActivityRepliesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getActivityRepliesResponseDescriptor = $convert.base64Decode(
    'ChpHZXRBY3Rpdml0eVJlcGxpZXNSZXNwb25zZRIwCglwYWdlX2luZm8YASABKAsyEy5nb29kYW'
    '5pbWUuUGFnZUluZm9SCHBhZ2VJbmZvEhQKBXRvdGFsGAIgASgFUgV0b3RhbBIyCgdyZXBsaWVz'
    'GAMgAygLMhguZ29vZGFuaW1lLkFjdGl2aXR5UmVwbHlSB3JlcGxpZXMSFAoFZXJyb3IYBCABKA'
    'lSBWVycm9y');

@$core.Deprecated('Use saveActivityReplyRequestDescriptor instead')
const SaveActivityReplyRequest$json = {
  '1': 'SaveActivityReplyRequest',
  '2': [
    {'1': 'activity_id', '3': 1, '4': 1, '5': 5, '10': 'activityId'},
    {'1': 'text', '3': 2, '4': 1, '5': 9, '10': 'text'},
    {
      '1': 'reply_id',
      '3': 3,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'replyId',
      '17': true
    },
  ],
  '8': [
    {'1': '_reply_id'},
  ],
};

/// Descriptor for `SaveActivityReplyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveActivityReplyRequestDescriptor = $convert.base64Decode(
    'ChhTYXZlQWN0aXZpdHlSZXBseVJlcXVlc3QSHwoLYWN0aXZpdHlfaWQYASABKAVSCmFjdGl2aX'
    'R5SWQSEgoEdGV4dBgCIAEoCVIEdGV4dBIeCghyZXBseV9pZBgDIAEoBUgAUgdyZXBseUlkiAEB'
    'QgsKCV9yZXBseV9pZA==');

@$core.Deprecated('Use saveActivityReplyResponseDescriptor instead')
const SaveActivityReplyResponse$json = {
  '1': 'SaveActivityReplyResponse',
  '2': [
    {
      '1': 'reply',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.ActivityReply',
      '10': 'reply'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SaveActivityReplyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveActivityReplyResponseDescriptor =
    $convert.base64Decode(
        'ChlTYXZlQWN0aXZpdHlSZXBseVJlc3BvbnNlEi4KBXJlcGx5GAEgASgLMhguZ29vZGFuaW1lLk'
        'FjdGl2aXR5UmVwbHlSBXJlcGx5EhQKBWVycm9yGAIgASgJUgVlcnJvcg==');

@$core.Deprecated('Use toggleActivityReplyLikeRequestDescriptor instead')
const ToggleActivityReplyLikeRequest$json = {
  '1': 'ToggleActivityReplyLikeRequest',
  '2': [
    {'1': 'reply_id', '3': 1, '4': 1, '5': 5, '10': 'replyId'},
  ],
};

/// Descriptor for `ToggleActivityReplyLikeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleActivityReplyLikeRequestDescriptor =
    $convert.base64Decode(
        'Ch5Ub2dnbGVBY3Rpdml0eVJlcGx5TGlrZVJlcXVlc3QSGQoIcmVwbHlfaWQYASABKAVSB3JlcG'
        'x5SWQ=');

@$core.Deprecated('Use toggleActivityReplyLikeResponseDescriptor instead')
const ToggleActivityReplyLikeResponse$json = {
  '1': 'ToggleActivityReplyLikeResponse',
  '2': [
    {'1': 'reply_id', '3': 1, '4': 1, '5': 5, '10': 'replyId'},
    {'1': 'liked_user_ids', '3': 2, '4': 3, '5': 5, '10': 'likedUserIds'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ToggleActivityReplyLikeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleActivityReplyLikeResponseDescriptor =
    $convert.base64Decode(
        'Ch9Ub2dnbGVBY3Rpdml0eVJlcGx5TGlrZVJlc3BvbnNlEhkKCHJlcGx5X2lkGAEgASgFUgdyZX'
        'BseUlkEiQKDmxpa2VkX3VzZXJfaWRzGAIgAygFUgxsaWtlZFVzZXJJZHMSFAoFZXJyb3IYAyAB'
        'KAlSBWVycm9y');

@$core.Deprecated('Use saveTextActivityRequestDescriptor instead')
const SaveTextActivityRequest$json = {
  '1': 'SaveTextActivityRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'text', '3': 2, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `SaveTextActivityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveTextActivityRequestDescriptor =
    $convert.base64Decode(
        'ChdTYXZlVGV4dEFjdGl2aXR5UmVxdWVzdBIOCgJpZBgBIAEoBVICaWQSEgoEdGV4dBgCIAEoCV'
        'IEdGV4dA==');

@$core.Deprecated('Use saveTextActivityResponseDescriptor instead')
const SaveTextActivityResponse$json = {
  '1': 'SaveTextActivityResponse',
  '2': [
    {
      '1': 'activity',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserActivity',
      '10': 'activity'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SaveTextActivityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveTextActivityResponseDescriptor =
    $convert.base64Decode(
        'ChhTYXZlVGV4dEFjdGl2aXR5UmVzcG9uc2USMwoIYWN0aXZpdHkYASABKAsyFy5nb29kYW5pbW'
        'UuVXNlckFjdGl2aXR5UghhY3Rpdml0eRIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use saveMessageActivityRequestDescriptor instead')
const SaveMessageActivityRequest$json = {
  '1': 'SaveMessageActivityRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'recipient_id', '3': 2, '4': 1, '5': 5, '10': 'recipientId'},
    {'1': 'message', '3': 3, '4': 1, '5': 9, '10': 'message'},
    {'1': 'is_private', '3': 4, '4': 1, '5': 8, '10': 'isPrivate'},
  ],
};

/// Descriptor for `SaveMessageActivityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveMessageActivityRequestDescriptor =
    $convert.base64Decode(
        'ChpTYXZlTWVzc2FnZUFjdGl2aXR5UmVxdWVzdBIOCgJpZBgBIAEoBVICaWQSIQoMcmVjaXBpZW'
        '50X2lkGAIgASgFUgtyZWNpcGllbnRJZBIYCgdtZXNzYWdlGAMgASgJUgdtZXNzYWdlEh0KCmlz'
        'X3ByaXZhdGUYBCABKAhSCWlzUHJpdmF0ZQ==');

@$core.Deprecated('Use saveMessageActivityResponseDescriptor instead')
const SaveMessageActivityResponse$json = {
  '1': 'SaveMessageActivityResponse',
  '2': [
    {
      '1': 'activity',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserActivity',
      '10': 'activity'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SaveMessageActivityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveMessageActivityResponseDescriptor =
    $convert.base64Decode(
        'ChtTYXZlTWVzc2FnZUFjdGl2aXR5UmVzcG9uc2USMwoIYWN0aXZpdHkYASABKAsyFy5nb29kYW'
        '5pbWUuVXNlckFjdGl2aXR5UghhY3Rpdml0eRIUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use deleteActivityRequestDescriptor instead')
const DeleteActivityRequest$json = {
  '1': 'DeleteActivityRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
  ],
};

/// Descriptor for `DeleteActivityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteActivityRequestDescriptor = $convert
    .base64Decode('ChVEZWxldGVBY3Rpdml0eVJlcXVlc3QSDgoCaWQYASABKAVSAmlk');

@$core.Deprecated('Use deleteActivityResponseDescriptor instead')
const DeleteActivityResponse$json = {
  '1': 'DeleteActivityResponse',
  '2': [
    {'1': 'deleted', '3': 1, '4': 1, '5': 8, '10': 'deleted'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `DeleteActivityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteActivityResponseDescriptor =
    $convert.base64Decode(
        'ChZEZWxldGVBY3Rpdml0eVJlc3BvbnNlEhgKB2RlbGV0ZWQYASABKAhSB2RlbGV0ZWQSFAoFZX'
        'Jyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use deleteActivityReplyRequestDescriptor instead')
const DeleteActivityReplyRequest$json = {
  '1': 'DeleteActivityReplyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
  ],
};

/// Descriptor for `DeleteActivityReplyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteActivityReplyRequestDescriptor =
    $convert.base64Decode(
        'ChpEZWxldGVBY3Rpdml0eVJlcGx5UmVxdWVzdBIOCgJpZBgBIAEoBVICaWQ=');

@$core.Deprecated('Use deleteActivityReplyResponseDescriptor instead')
const DeleteActivityReplyResponse$json = {
  '1': 'DeleteActivityReplyResponse',
  '2': [
    {'1': 'deleted', '3': 1, '4': 1, '5': 8, '10': 'deleted'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `DeleteActivityReplyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteActivityReplyResponseDescriptor =
    $convert.base64Decode(
        'ChtEZWxldGVBY3Rpdml0eVJlcGx5UmVzcG9uc2USGAoHZGVsZXRlZBgBIAEoCFIHZGVsZXRlZB'
        'IUCgVlcnJvchgCIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use airingScheduleItemDescriptor instead')
const AiringScheduleItem$json = {
  '1': 'AiringScheduleItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'airing_at', '3': 2, '4': 1, '5': 5, '10': 'airingAt'},
    {'1': 'time_until_airing', '3': 3, '4': 1, '5': 5, '10': 'timeUntilAiring'},
    {'1': 'episode', '3': 4, '4': 1, '5': 5, '10': 'episode'},
    {
      '1': 'media',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'media'
    },
    {'1': 'on_user_list', '3': 6, '4': 1, '5': 8, '10': 'onUserList'},
    {'1': 'user_list_status', '3': 7, '4': 1, '5': 9, '10': 'userListStatus'},
  ],
};

/// Descriptor for `AiringScheduleItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List airingScheduleItemDescriptor = $convert.base64Decode(
    'ChJBaXJpbmdTY2hlZHVsZUl0ZW0SDgoCaWQYASABKAVSAmlkEhsKCWFpcmluZ19hdBgCIAEoBV'
    'IIYWlyaW5nQXQSKgoRdGltZV91bnRpbF9haXJpbmcYAyABKAVSD3RpbWVVbnRpbEFpcmluZxIY'
    'CgdlcGlzb2RlGAQgASgFUgdlcGlzb2RlEikKBW1lZGlhGAUgASgLMhMuZ29vZGFuaW1lLk1lZG'
    'lhTWluUgVtZWRpYRIgCgxvbl91c2VyX2xpc3QYBiABKAhSCm9uVXNlckxpc3QSKAoQdXNlcl9s'
    'aXN0X3N0YXR1cxgHIAEoCVIOdXNlckxpc3RTdGF0dXM=');

@$core.Deprecated('Use getHomeDiscoveryRequestDescriptor instead')
const GetHomeDiscoveryRequest$json = {
  '1': 'GetHomeDiscoveryRequest',
  '2': [
    {'1': 'airing_at_greater', '3': 1, '4': 1, '5': 5, '10': 'airingAtGreater'},
    {'1': 'next_season', '3': 3, '4': 1, '5': 9, '10': 'nextSeason'},
    {'1': 'next_season_year', '3': 4, '4': 1, '5': 5, '10': 'nextSeasonYear'},
    {'1': 'is_adult', '3': 5, '4': 1, '5': 8, '10': 'isAdult'},
    {
      '1': 'stories_min_created_at',
      '3': 6,
      '4': 1,
      '5': 5,
      '10': 'storiesMinCreatedAt'
    },
    {'1': 'airing_media_ids', '3': 7, '4': 3, '5': 5, '10': 'airingMediaIds'},
    {'1': 'airing_at_lesser', '3': 8, '4': 1, '5': 5, '10': 'airingAtLesser'},
    {'1': 'current_season', '3': 9, '4': 1, '5': 9, '10': 'currentSeason'},
    {
      '1': 'current_season_year',
      '3': 10,
      '4': 1,
      '5': 5,
      '10': 'currentSeasonYear'
    },
    {
      '1': 'manga_start_date_greater',
      '3': 11,
      '4': 1,
      '5': 5,
      '10': 'mangaStartDateGreater'
    },
    {
      '1': 'manga_start_date_lesser',
      '3': 12,
      '4': 1,
      '5': 5,
      '10': 'mangaStartDateLesser'
    },
    {
      '1': 'manga_end_date_greater',
      '3': 13,
      '4': 1,
      '5': 5,
      '10': 'mangaEndDateGreater'
    },
    {'1': 'viewer_id', '3': 14, '4': 1, '5': 5, '10': 'viewerId'},
    {'1': 'sections', '3': 15, '4': 3, '5': 9, '10': 'sections'},
  ],
  '9': [
    {'1': 2, '2': 3},
  ],
};

/// Descriptor for `GetHomeDiscoveryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getHomeDiscoveryRequestDescriptor = $convert.base64Decode(
    'ChdHZXRIb21lRGlzY292ZXJ5UmVxdWVzdBIqChFhaXJpbmdfYXRfZ3JlYXRlchgBIAEoBVIPYW'
    'lyaW5nQXRHcmVhdGVyEh8KC25leHRfc2Vhc29uGAMgASgJUgpuZXh0U2Vhc29uEigKEG5leHRf'
    'c2Vhc29uX3llYXIYBCABKAVSDm5leHRTZWFzb25ZZWFyEhkKCGlzX2FkdWx0GAUgASgIUgdpc0'
    'FkdWx0EjMKFnN0b3JpZXNfbWluX2NyZWF0ZWRfYXQYBiABKAVSE3N0b3JpZXNNaW5DcmVhdGVk'
    'QXQSKAoQYWlyaW5nX21lZGlhX2lkcxgHIAMoBVIOYWlyaW5nTWVkaWFJZHMSKAoQYWlyaW5nX2'
    'F0X2xlc3NlchgIIAEoBVIOYWlyaW5nQXRMZXNzZXISJQoOY3VycmVudF9zZWFzb24YCSABKAlS'
    'DWN1cnJlbnRTZWFzb24SLgoTY3VycmVudF9zZWFzb25feWVhchgKIAEoBVIRY3VycmVudFNlYX'
    'NvblllYXISNwoYbWFuZ2Ffc3RhcnRfZGF0ZV9ncmVhdGVyGAsgASgFUhVtYW5nYVN0YXJ0RGF0'
    'ZUdyZWF0ZXISNQoXbWFuZ2Ffc3RhcnRfZGF0ZV9sZXNzZXIYDCABKAVSFG1hbmdhU3RhcnREYX'
    'RlTGVzc2VyEjMKFm1hbmdhX2VuZF9kYXRlX2dyZWF0ZXIYDSABKAVSE21hbmdhRW5kRGF0ZUdy'
    'ZWF0ZXISGwoJdmlld2VyX2lkGA4gASgFUgh2aWV3ZXJJZBIaCghzZWN0aW9ucxgPIAMoCVIIc2'
    'VjdGlvbnNKBAgCEAM=');

@$core.Deprecated('Use getHomeDiscoveryResponseDescriptor instead')
const GetHomeDiscoveryResponse$json = {
  '1': 'GetHomeDiscoveryResponse',
  '2': [
    {
      '1': 'stories',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.UserActivity',
      '10': 'stories'
    },
    {
      '1': 'airing_soon',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.AiringScheduleItem',
      '10': 'airingSoon'
    },
    {
      '1': 'trending_anime',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'trendingAnime'
    },
    {
      '1': 'trending_manga',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'trendingManga'
    },
    {
      '1': 'next_season_anime',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'nextSeasonAnime'
    },
    {
      '1': 'newly_added_anime',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'newlyAddedAnime'
    },
    {
      '1': 'newly_added_manga',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'newlyAddedManga'
    },
    {'1': 'error', '3': 8, '4': 1, '5': 9, '10': 'error'},
    {
      '1': 'trending_anime_has_next_page',
      '3': 9,
      '4': 1,
      '5': 8,
      '10': 'trendingAnimeHasNextPage'
    },
    {
      '1': 'trending_manga_has_next_page',
      '3': 10,
      '4': 1,
      '5': 8,
      '10': 'trendingMangaHasNextPage'
    },
    {
      '1': 'next_season_anime_has_next_page',
      '3': 11,
      '4': 1,
      '5': 8,
      '10': 'nextSeasonAnimeHasNextPage'
    },
    {
      '1': 'newly_added_anime_has_next_page',
      '3': 12,
      '4': 1,
      '5': 8,
      '10': 'newlyAddedAnimeHasNextPage'
    },
    {
      '1': 'newly_added_manga_has_next_page',
      '3': 13,
      '4': 1,
      '5': 8,
      '10': 'newlyAddedMangaHasNextPage'
    },
    {
      '1': 'current_season_anime',
      '3': 14,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'currentSeasonAnime'
    },
    {
      '1': 'current_season_anime_has_next_page',
      '3': 15,
      '4': 1,
      '5': 8,
      '10': 'currentSeasonAnimeHasNextPage'
    },
    {
      '1': 'new_this_year_manga',
      '3': 16,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'newThisYearManga'
    },
    {
      '1': 'new_this_year_manga_has_next_page',
      '3': 17,
      '4': 1,
      '5': 8,
      '10': 'newThisYearMangaHasNextPage'
    },
    {
      '1': 'recently_finished_manga',
      '3': 18,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'recentlyFinishedManga'
    },
    {
      '1': 'recently_finished_manga_has_next_page',
      '3': 19,
      '4': 1,
      '5': 8,
      '10': 'recentlyFinishedMangaHasNextPage'
    },
    {
      '1': 'recommended_anime',
      '3': 20,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'recommendedAnime'
    },
    {
      '1': 'recommended_manga',
      '3': 21,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'recommendedManga'
    },
    {
      '1': 'catalog_updated_at',
      '3': 22,
      '4': 1,
      '5': 5,
      '10': 'catalogUpdatedAt'
    },
    {
      '1': 'recommendations_updated_at',
      '3': 23,
      '4': 1,
      '5': 5,
      '10': 'recommendationsUpdatedAt'
    },
    {'1': 'fetched_sections', '3': 24, '4': 3, '5': 9, '10': 'fetchedSections'},
  ],
};

/// Descriptor for `GetHomeDiscoveryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getHomeDiscoveryResponseDescriptor = $convert.base64Decode(
    'ChhHZXRIb21lRGlzY292ZXJ5UmVzcG9uc2USMQoHc3RvcmllcxgBIAMoCzIXLmdvb2RhbmltZS'
    '5Vc2VyQWN0aXZpdHlSB3N0b3JpZXMSPgoLYWlyaW5nX3Nvb24YAiADKAsyHS5nb29kYW5pbWUu'
    'QWlyaW5nU2NoZWR1bGVJdGVtUgphaXJpbmdTb29uEjoKDnRyZW5kaW5nX2FuaW1lGAMgAygLMh'
    'MuZ29vZGFuaW1lLk1lZGlhTWluUg10cmVuZGluZ0FuaW1lEjoKDnRyZW5kaW5nX21hbmdhGAQg'
    'AygLMhMuZ29vZGFuaW1lLk1lZGlhTWluUg10cmVuZGluZ01hbmdhEj8KEW5leHRfc2Vhc29uX2'
    'FuaW1lGAUgAygLMhMuZ29vZGFuaW1lLk1lZGlhTWluUg9uZXh0U2Vhc29uQW5pbWUSPwoRbmV3'
    'bHlfYWRkZWRfYW5pbWUYBiADKAsyEy5nb29kYW5pbWUuTWVkaWFNaW5SD25ld2x5QWRkZWRBbm'
    'ltZRI/ChFuZXdseV9hZGRlZF9tYW5nYRgHIAMoCzITLmdvb2RhbmltZS5NZWRpYU1pblIPbmV3'
    'bHlBZGRlZE1hbmdhEhQKBWVycm9yGAggASgJUgVlcnJvchI+Chx0cmVuZGluZ19hbmltZV9oYX'
    'NfbmV4dF9wYWdlGAkgASgIUhh0cmVuZGluZ0FuaW1lSGFzTmV4dFBhZ2USPgocdHJlbmRpbmdf'
    'bWFuZ2FfaGFzX25leHRfcGFnZRgKIAEoCFIYdHJlbmRpbmdNYW5nYUhhc05leHRQYWdlEkMKH2'
    '5leHRfc2Vhc29uX2FuaW1lX2hhc19uZXh0X3BhZ2UYCyABKAhSGm5leHRTZWFzb25BbmltZUhh'
    'c05leHRQYWdlEkMKH25ld2x5X2FkZGVkX2FuaW1lX2hhc19uZXh0X3BhZ2UYDCABKAhSGm5ld2'
    'x5QWRkZWRBbmltZUhhc05leHRQYWdlEkMKH25ld2x5X2FkZGVkX21hbmdhX2hhc19uZXh0X3Bh'
    'Z2UYDSABKAhSGm5ld2x5QWRkZWRNYW5nYUhhc05leHRQYWdlEkUKFGN1cnJlbnRfc2Vhc29uX2'
    'FuaW1lGA4gAygLMhMuZ29vZGFuaW1lLk1lZGlhTWluUhJjdXJyZW50U2Vhc29uQW5pbWUSSQoi'
    'Y3VycmVudF9zZWFzb25fYW5pbWVfaGFzX25leHRfcGFnZRgPIAEoCFIdY3VycmVudFNlYXNvbk'
    'FuaW1lSGFzTmV4dFBhZ2USQgoTbmV3X3RoaXNfeWVhcl9tYW5nYRgQIAMoCzITLmdvb2Rhbmlt'
    'ZS5NZWRpYU1pblIQbmV3VGhpc1llYXJNYW5nYRJGCiFuZXdfdGhpc195ZWFyX21hbmdhX2hhc1'
    '9uZXh0X3BhZ2UYESABKAhSG25ld1RoaXNZZWFyTWFuZ2FIYXNOZXh0UGFnZRJLChdyZWNlbnRs'
    'eV9maW5pc2hlZF9tYW5nYRgSIAMoCzITLmdvb2RhbmltZS5NZWRpYU1pblIVcmVjZW50bHlGaW'
    '5pc2hlZE1hbmdhEk8KJXJlY2VudGx5X2ZpbmlzaGVkX21hbmdhX2hhc19uZXh0X3BhZ2UYEyAB'
    'KAhSIHJlY2VudGx5RmluaXNoZWRNYW5nYUhhc05leHRQYWdlEkAKEXJlY29tbWVuZGVkX2FuaW'
    '1lGBQgAygLMhMuZ29vZGFuaW1lLk1lZGlhTWluUhByZWNvbW1lbmRlZEFuaW1lEkAKEXJlY29t'
    'bWVuZGVkX21hbmdhGBUgAygLMhMuZ29vZGFuaW1lLk1lZGlhTWluUhByZWNvbW1lbmRlZE1hbm'
    'dhEiwKEmNhdGFsb2dfdXBkYXRlZF9hdBgWIAEoBVIQY2F0YWxvZ1VwZGF0ZWRBdBI8ChpyZWNv'
    'bW1lbmRhdGlvbnNfdXBkYXRlZF9hdBgXIAEoBVIYcmVjb21tZW5kYXRpb25zVXBkYXRlZEF0Ei'
    'kKEGZldGNoZWRfc2VjdGlvbnMYGCADKAlSD2ZldGNoZWRTZWN0aW9ucw==');

@$core.Deprecated('Use getDiscoverySectionPageRequestDescriptor instead')
const GetDiscoverySectionPageRequest$json = {
  '1': 'GetDiscoverySectionPageRequest',
  '2': [
    {'1': 'section', '3': 1, '4': 1, '5': 9, '10': 'section'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'next_season', '3': 4, '4': 1, '5': 9, '10': 'nextSeason'},
    {'1': 'next_season_year', '3': 5, '4': 1, '5': 5, '10': 'nextSeasonYear'},
    {'1': 'is_adult', '3': 6, '4': 1, '5': 8, '10': 'isAdult'},
    {'1': 'current_season', '3': 7, '4': 1, '5': 9, '10': 'currentSeason'},
    {
      '1': 'current_season_year',
      '3': 8,
      '4': 1,
      '5': 5,
      '10': 'currentSeasonYear'
    },
    {
      '1': 'start_date_greater',
      '3': 9,
      '4': 1,
      '5': 5,
      '10': 'startDateGreater'
    },
    {
      '1': 'start_date_lesser',
      '3': 10,
      '4': 1,
      '5': 5,
      '10': 'startDateLesser'
    },
    {'1': 'end_date_greater', '3': 11, '4': 1, '5': 5, '10': 'endDateGreater'},
  ],
};

/// Descriptor for `GetDiscoverySectionPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDiscoverySectionPageRequestDescriptor = $convert.base64Decode(
    'Ch5HZXREaXNjb3ZlcnlTZWN0aW9uUGFnZVJlcXVlc3QSGAoHc2VjdGlvbhgBIAEoCVIHc2VjdG'
    'lvbhISCgRwYWdlGAIgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAMgASgFUgdwZXJQYWdlEh8KC25l'
    'eHRfc2Vhc29uGAQgASgJUgpuZXh0U2Vhc29uEigKEG5leHRfc2Vhc29uX3llYXIYBSABKAVSDm'
    '5leHRTZWFzb25ZZWFyEhkKCGlzX2FkdWx0GAYgASgIUgdpc0FkdWx0EiUKDmN1cnJlbnRfc2Vh'
    'c29uGAcgASgJUg1jdXJyZW50U2Vhc29uEi4KE2N1cnJlbnRfc2Vhc29uX3llYXIYCCABKAVSEW'
    'N1cnJlbnRTZWFzb25ZZWFyEiwKEnN0YXJ0X2RhdGVfZ3JlYXRlchgJIAEoBVIQc3RhcnREYXRl'
    'R3JlYXRlchIqChFzdGFydF9kYXRlX2xlc3NlchgKIAEoBVIPc3RhcnREYXRlTGVzc2VyEigKEG'
    'VuZF9kYXRlX2dyZWF0ZXIYCyABKAVSDmVuZERhdGVHcmVhdGVy');

@$core.Deprecated('Use getDiscoverySectionPageResponseDescriptor instead')
const GetDiscoverySectionPageResponse$json = {
  '1': 'GetDiscoverySectionPageResponse',
  '2': [
    {
      '1': 'media',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'media'
    },
    {
      '1': 'page_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetDiscoverySectionPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDiscoverySectionPageResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXREaXNjb3ZlcnlTZWN0aW9uUGFnZVJlc3BvbnNlEikKBW1lZGlhGAEgAygLMhMuZ29vZG'
        'FuaW1lLk1lZGlhTWluUgVtZWRpYRIwCglwYWdlX2luZm8YAiABKAsyEy5nb29kYW5pbWUuUGFn'
        'ZUluZm9SCHBhZ2VJbmZvEhQKBWVycm9yGAMgASgJUgVlcnJvcg==');

@$core.Deprecated('Use getActivityFeedRequestDescriptor instead')
const GetActivityFeedRequest$json = {
  '1': 'GetActivityFeedRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'is_following', '3': 3, '4': 1, '5': 8, '10': 'isFollowing'},
    {'1': 'has_replies', '3': 4, '4': 1, '5': 8, '10': 'hasReplies'},
    {'1': 'type_in', '3': 5, '4': 3, '5': 9, '10': 'typeIn'},
  ],
};

/// Descriptor for `GetActivityFeedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getActivityFeedRequestDescriptor = $convert.base64Decode(
    'ChZHZXRBY3Rpdml0eUZlZWRSZXF1ZXN0EhIKBHBhZ2UYASABKAVSBHBhZ2USGQoIcGVyX3BhZ2'
    'UYAiABKAVSB3BlclBhZ2USIQoMaXNfZm9sbG93aW5nGAMgASgIUgtpc0ZvbGxvd2luZxIfCgto'
    'YXNfcmVwbGllcxgEIAEoCFIKaGFzUmVwbGllcxIXCgd0eXBlX2luGAUgAygJUgZ0eXBlSW4=');

@$core.Deprecated('Use getActivityFeedResponseDescriptor instead')
const GetActivityFeedResponse$json = {
  '1': 'GetActivityFeedResponse',
  '2': [
    {
      '1': 'page_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {
      '1': 'activities',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.UserActivity',
      '10': 'activities'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetActivityFeedResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getActivityFeedResponseDescriptor = $convert.base64Decode(
    'ChdHZXRBY3Rpdml0eUZlZWRSZXNwb25zZRIwCglwYWdlX2luZm8YASABKAsyEy5nb29kYW5pbW'
    'UuUGFnZUluZm9SCHBhZ2VJbmZvEjcKCmFjdGl2aXRpZXMYAiADKAsyFy5nb29kYW5pbWUuVXNl'
    'ckFjdGl2aXR5UgphY3Rpdml0aWVzEhQKBWVycm9yGAMgASgJUgVlcnJvcg==');

@$core.Deprecated('Use getNotificationsRequestDescriptor instead')
const GetNotificationsRequest$json = {
  '1': 'GetNotificationsRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'type_in', '3': 3, '4': 3, '5': 9, '10': 'typeIn'},
    {
      '1': 'reset_notification_count',
      '3': 4,
      '4': 1,
      '5': 8,
      '10': 'resetNotificationCount'
    },
  ],
};

/// Descriptor for `GetNotificationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getNotificationsRequestDescriptor = $convert.base64Decode(
    'ChdHZXROb3RpZmljYXRpb25zUmVxdWVzdBISCgRwYWdlGAEgASgFUgRwYWdlEhkKCHBlcl9wYW'
    'dlGAIgASgFUgdwZXJQYWdlEhcKB3R5cGVfaW4YAyADKAlSBnR5cGVJbhI4ChhyZXNldF9ub3Rp'
    'ZmljYXRpb25fY291bnQYBCABKAhSFnJlc2V0Tm90aWZpY2F0aW9uQ291bnQ=');

@$core.Deprecated('Use getNotificationsResponseDescriptor instead')
const GetNotificationsResponse$json = {
  '1': 'GetNotificationsResponse',
  '2': [
    {
      '1': 'page_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.goodanime.PageInfo',
      '10': 'pageInfo'
    },
    {
      '1': 'notifications',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.goodanime.NotificationItem',
      '10': 'notifications'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetNotificationsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getNotificationsResponseDescriptor = $convert.base64Decode(
    'ChhHZXROb3RpZmljYXRpb25zUmVzcG9uc2USMAoJcGFnZV9pbmZvGAEgASgLMhMuZ29vZGFuaW'
    '1lLlBhZ2VJbmZvUghwYWdlSW5mbxJBCg1ub3RpZmljYXRpb25zGAIgAygLMhsuZ29vZGFuaW1l'
    'Lk5vdGlmaWNhdGlvbkl0ZW1SDW5vdGlmaWNhdGlvbnMSFAoFZXJyb3IYAyABKAlSBWVycm9y');

@$core.Deprecated('Use getUnreadNotificationCountResponseDescriptor instead')
const GetUnreadNotificationCountResponse$json = {
  '1': 'GetUnreadNotificationCountResponse',
  '2': [
    {'1': 'unread_count', '3': 1, '4': 1, '5': 5, '10': 'unreadCount'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `GetUnreadNotificationCountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUnreadNotificationCountResponseDescriptor =
    $convert.base64Decode(
        'CiJHZXRVbnJlYWROb3RpZmljYXRpb25Db3VudFJlc3BvbnNlEiEKDHVucmVhZF9jb3VudBgBIA'
        'EoBVILdW5yZWFkQ291bnQSFAoFZXJyb3IYAiABKAlSBWVycm9y');

@$core.Deprecated('Use respondFollowRequestRequestDescriptor instead')
const RespondFollowRequestRequest$json = {
  '1': 'RespondFollowRequestRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'approve', '3': 2, '4': 1, '5': 8, '10': 'approve'},
  ],
};

/// Descriptor for `RespondFollowRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondFollowRequestRequestDescriptor =
    $convert.base64Decode(
        'ChtSZXNwb25kRm9sbG93UmVxdWVzdFJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoBVIGdXNlcklkEh'
        'gKB2FwcHJvdmUYAiABKAhSB2FwcHJvdmU=');

@$core.Deprecated('Use respondFollowRequestResponseDescriptor instead')
const RespondFollowRequestResponse$json = {
  '1': 'RespondFollowRequestResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'is_follower', '3': 2, '4': 1, '5': 8, '10': 'isFollower'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `RespondFollowRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondFollowRequestResponseDescriptor =
    $convert.base64Decode(
        'ChxSZXNwb25kRm9sbG93UmVxdWVzdFJlc3BvbnNlEhcKB3VzZXJfaWQYASABKAVSBnVzZXJJZB'
        'IfCgtpc19mb2xsb3dlchgCIAEoCFIKaXNGb2xsb3dlchIUCgVlcnJvchgDIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use updateUserOptionsRequestDescriptor instead')
const UpdateUserOptionsRequest$json = {
  '1': 'UpdateUserOptionsRequest',
  '2': [
    {
      '1': 'title_language',
      '3': 1,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'titleLanguage',
      '17': true
    },
    {
      '1': 'staff_name_language',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'staffNameLanguage',
      '17': true
    },
    {
      '1': 'display_adult_content',
      '3': 3,
      '4': 1,
      '5': 8,
      '9': 2,
      '10': 'displayAdultContent',
      '17': true
    },
    {
      '1': 'include_adult_content_in_search',
      '3': 4,
      '4': 1,
      '5': 8,
      '9': 3,
      '10': 'includeAdultContentInSearch',
      '17': true
    },
    {
      '1': 'display_adult_activities',
      '3': 5,
      '4': 1,
      '5': 8,
      '9': 4,
      '10': 'displayAdultActivities',
      '17': true
    },
    {
      '1': 'restrict_messages_to_following',
      '3': 6,
      '4': 1,
      '5': 8,
      '9': 5,
      '10': 'restrictMessagesToFollowing',
      '17': true
    },
    {
      '1': 'timezone',
      '3': 7,
      '4': 1,
      '5': 9,
      '9': 6,
      '10': 'timezone',
      '17': true
    },
    {
      '1': 'activity_merge_time',
      '3': 8,
      '4': 1,
      '5': 5,
      '9': 7,
      '10': 'activityMergeTime',
      '17': true
    },
    {'1': 'about', '3': 9, '4': 1, '5': 9, '9': 8, '10': 'about', '17': true},
    {
      '1': 'airing_notifications',
      '3': 10,
      '4': 1,
      '5': 8,
      '9': 9,
      '10': 'airingNotifications',
      '17': true
    },
    {
      '1': 'notification_options',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.goodanime.NotificationOption',
      '10': 'notificationOptions'
    },
  ],
  '8': [
    {'1': '_title_language'},
    {'1': '_staff_name_language'},
    {'1': '_display_adult_content'},
    {'1': '_include_adult_content_in_search'},
    {'1': '_display_adult_activities'},
    {'1': '_restrict_messages_to_following'},
    {'1': '_timezone'},
    {'1': '_activity_merge_time'},
    {'1': '_about'},
    {'1': '_airing_notifications'},
  ],
};

/// Descriptor for `UpdateUserOptionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserOptionsRequestDescriptor = $convert.base64Decode(
    'ChhVcGRhdGVVc2VyT3B0aW9uc1JlcXVlc3QSKgoOdGl0bGVfbGFuZ3VhZ2UYASABKAlIAFINdG'
    'l0bGVMYW5ndWFnZYgBARIzChNzdGFmZl9uYW1lX2xhbmd1YWdlGAIgASgJSAFSEXN0YWZmTmFt'
    'ZUxhbmd1YWdliAEBEjcKFWRpc3BsYXlfYWR1bHRfY29udGVudBgDIAEoCEgCUhNkaXNwbGF5QW'
    'R1bHRDb250ZW50iAEBEkkKH2luY2x1ZGVfYWR1bHRfY29udGVudF9pbl9zZWFyY2gYBCABKAhI'
    'A1IbaW5jbHVkZUFkdWx0Q29udGVudEluU2VhcmNoiAEBEj0KGGRpc3BsYXlfYWR1bHRfYWN0aX'
    'ZpdGllcxgFIAEoCEgEUhZkaXNwbGF5QWR1bHRBY3Rpdml0aWVziAEBEkgKHnJlc3RyaWN0X21l'
    'c3NhZ2VzX3RvX2ZvbGxvd2luZxgGIAEoCEgFUhtyZXN0cmljdE1lc3NhZ2VzVG9Gb2xsb3dpbm'
    'eIAQESHwoIdGltZXpvbmUYByABKAlIBlIIdGltZXpvbmWIAQESMwoTYWN0aXZpdHlfbWVyZ2Vf'
    'dGltZRgIIAEoBUgHUhFhY3Rpdml0eU1lcmdlVGltZYgBARIZCgVhYm91dBgJIAEoCUgIUgVhYm'
    '91dIgBARI2ChRhaXJpbmdfbm90aWZpY2F0aW9ucxgKIAEoCEgJUhNhaXJpbmdOb3RpZmljYXRp'
    'b25ziAEBElAKFG5vdGlmaWNhdGlvbl9vcHRpb25zGAsgAygLMh0uZ29vZGFuaW1lLk5vdGlmaW'
    'NhdGlvbk9wdGlvblITbm90aWZpY2F0aW9uT3B0aW9uc0IRCg9fdGl0bGVfbGFuZ3VhZ2VCFgoU'
    'X3N0YWZmX25hbWVfbGFuZ3VhZ2VCGAoWX2Rpc3BsYXlfYWR1bHRfY29udGVudEIiCiBfaW5jbH'
    'VkZV9hZHVsdF9jb250ZW50X2luX3NlYXJjaEIbChlfZGlzcGxheV9hZHVsdF9hY3Rpdml0aWVz'
    'QiEKH19yZXN0cmljdF9tZXNzYWdlc190b19mb2xsb3dpbmdCCwoJX3RpbWV6b25lQhYKFF9hY3'
    'Rpdml0eV9tZXJnZV90aW1lQggKBl9hYm91dEIXChVfYWlyaW5nX25vdGlmaWNhdGlvbnM=');

@$core.Deprecated('Use updateUserOptionsResponseDescriptor instead')
const UpdateUserOptionsResponse$json = {
  '1': 'UpdateUserOptionsResponse',
  '2': [
    {'1': 'title_language', '3': 1, '4': 1, '5': 9, '10': 'titleLanguage'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {
      '1': 'staff_name_language',
      '3': 3,
      '4': 1,
      '5': 9,
      '10': 'staffNameLanguage'
    },
    {
      '1': 'display_adult_content',
      '3': 4,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'displayAdultContent',
      '17': true
    },
    {
      '1': 'include_adult_content_in_search',
      '3': 5,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'includeAdultContentInSearch',
      '17': true
    },
    {
      '1': 'display_adult_activities',
      '3': 6,
      '4': 1,
      '5': 8,
      '9': 2,
      '10': 'displayAdultActivities',
      '17': true
    },
    {
      '1': 'restrict_messages_to_following',
      '3': 7,
      '4': 1,
      '5': 8,
      '9': 3,
      '10': 'restrictMessagesToFollowing',
      '17': true
    },
    {
      '1': 'timezone',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 4,
      '10': 'timezone',
      '17': true
    },
    {
      '1': 'activity_merge_time',
      '3': 9,
      '4': 1,
      '5': 5,
      '9': 5,
      '10': 'activityMergeTime',
      '17': true
    },
    {'1': 'about', '3': 10, '4': 1, '5': 9, '9': 6, '10': 'about', '17': true},
    {
      '1': 'airing_notifications',
      '3': 11,
      '4': 1,
      '5': 8,
      '9': 7,
      '10': 'airingNotifications',
      '17': true
    },
    {
      '1': 'notification_options',
      '3': 12,
      '4': 3,
      '5': 11,
      '6': '.goodanime.NotificationOption',
      '10': 'notificationOptions'
    },
  ],
  '8': [
    {'1': '_display_adult_content'},
    {'1': '_include_adult_content_in_search'},
    {'1': '_display_adult_activities'},
    {'1': '_restrict_messages_to_following'},
    {'1': '_timezone'},
    {'1': '_activity_merge_time'},
    {'1': '_about'},
    {'1': '_airing_notifications'},
  ],
};

/// Descriptor for `UpdateUserOptionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserOptionsResponseDescriptor = $convert.base64Decode(
    'ChlVcGRhdGVVc2VyT3B0aW9uc1Jlc3BvbnNlEiUKDnRpdGxlX2xhbmd1YWdlGAEgASgJUg10aX'
    'RsZUxhbmd1YWdlEhQKBWVycm9yGAIgASgJUgVlcnJvchIuChNzdGFmZl9uYW1lX2xhbmd1YWdl'
    'GAMgASgJUhFzdGFmZk5hbWVMYW5ndWFnZRI3ChVkaXNwbGF5X2FkdWx0X2NvbnRlbnQYBCABKA'
    'hIAFITZGlzcGxheUFkdWx0Q29udGVudIgBARJJCh9pbmNsdWRlX2FkdWx0X2NvbnRlbnRfaW5f'
    'c2VhcmNoGAUgASgISAFSG2luY2x1ZGVBZHVsdENvbnRlbnRJblNlYXJjaIgBARI9ChhkaXNwbG'
    'F5X2FkdWx0X2FjdGl2aXRpZXMYBiABKAhIAlIWZGlzcGxheUFkdWx0QWN0aXZpdGllc4gBARJI'
    'Ch5yZXN0cmljdF9tZXNzYWdlc190b19mb2xsb3dpbmcYByABKAhIA1IbcmVzdHJpY3RNZXNzYW'
    'dlc1RvRm9sbG93aW5niAEBEh8KCHRpbWV6b25lGAggASgJSARSCHRpbWV6b25liAEBEjMKE2Fj'
    'dGl2aXR5X21lcmdlX3RpbWUYCSABKAVIBVIRYWN0aXZpdHlNZXJnZVRpbWWIAQESGQoFYWJvdX'
    'QYCiABKAlIBlIFYWJvdXSIAQESNgoUYWlyaW5nX25vdGlmaWNhdGlvbnMYCyABKAhIB1ITYWly'
    'aW5nTm90aWZpY2F0aW9uc4gBARJQChRub3RpZmljYXRpb25fb3B0aW9ucxgMIAMoCzIdLmdvb2'
    'RhbmltZS5Ob3RpZmljYXRpb25PcHRpb25SE25vdGlmaWNhdGlvbk9wdGlvbnNCGAoWX2Rpc3Bs'
    'YXlfYWR1bHRfY29udGVudEIiCiBfaW5jbHVkZV9hZHVsdF9jb250ZW50X2luX3NlYXJjaEIbCh'
    'lfZGlzcGxheV9hZHVsdF9hY3Rpdml0aWVzQiEKH19yZXN0cmljdF9tZXNzYWdlc190b19mb2xs'
    'b3dpbmdCCwoJX3RpbWV6b25lQhYKFF9hY3Rpdml0eV9tZXJnZV90aW1lQggKBl9hYm91dEIXCh'
    'VfYWlyaW5nX25vdGlmaWNhdGlvbnM=');
