// This is a generated file - do not edit.
//
// Generated from viewer.proto.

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

@$core.Deprecated('Use viewerAvatarDescriptor instead')
const ViewerAvatar$json = {
  '1': 'ViewerAvatar',
  '2': [
    {'1': 'medium', '3': 1, '4': 1, '5': 9, '10': 'medium'},
  ],
};

/// Descriptor for `ViewerAvatar`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List viewerAvatarDescriptor = $convert
    .base64Decode('CgxWaWV3ZXJBdmF0YXISFgoGbWVkaXVtGAEgASgJUgZtZWRpdW0=');

@$core.Deprecated('Use notificationOptionDescriptor instead')
const NotificationOption$json = {
  '1': 'NotificationOption',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'enabled', '3': 2, '4': 1, '5': 8, '10': 'enabled'},
  ],
};

/// Descriptor for `NotificationOption`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationOptionDescriptor = $convert.base64Decode(
    'ChJOb3RpZmljYXRpb25PcHRpb24SEgoEdHlwZRgBIAEoCVIEdHlwZRIYCgdlbmFibGVkGAIgAS'
    'gIUgdlbmFibGVk');

@$core.Deprecated('Use viewerDescriptor instead')
const Viewer$json = {
  '1': 'Viewer',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 5, '10': 'createdAt'},
    {
      '1': 'avatar',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.goodanime.ViewerAvatar',
      '10': 'avatar'
    },
    {
      '1': 'anime_custom_lists',
      '3': 5,
      '4': 3,
      '5': 9,
      '10': 'animeCustomLists'
    },
    {
      '1': 'manga_custom_lists',
      '3': 6,
      '4': 3,
      '5': 9,
      '10': 'mangaCustomLists'
    },
    {
      '1': 'unread_notification_count',
      '3': 7,
      '4': 1,
      '5': 5,
      '10': 'unreadNotificationCount'
    },
    {'1': 'title_language', '3': 8, '4': 1, '5': 9, '10': 'titleLanguage'},
    {
      '1': 'staff_name_language',
      '3': 9,
      '4': 1,
      '5': 9,
      '10': 'staffNameLanguage'
    },
    {
      '1': 'display_adult_content',
      '3': 10,
      '4': 1,
      '5': 8,
      '10': 'displayAdultContent'
    },
    {
      '1': 'include_adult_content_in_search',
      '3': 11,
      '4': 1,
      '5': 8,
      '10': 'includeAdultContentInSearch'
    },
    {
      '1': 'display_adult_activities',
      '3': 12,
      '4': 1,
      '5': 8,
      '10': 'displayAdultActivities'
    },
    {
      '1': 'restrict_messages_to_following',
      '3': 13,
      '4': 1,
      '5': 8,
      '10': 'restrictMessagesToFollowing'
    },
    {'1': 'privacy', '3': 14, '4': 1, '5': 9, '10': 'privacy'},
    {'1': 'timezone', '3': 15, '4': 1, '5': 9, '10': 'timezone'},
    {
      '1': 'activity_merge_time',
      '3': 16,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'activityMergeTime',
      '17': true
    },
    {
      '1': 'airing_notifications',
      '3': 17,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'airingNotifications',
      '17': true
    },
    {
      '1': 'notification_options',
      '3': 18,
      '4': 3,
      '5': 11,
      '6': '.goodanime.NotificationOption',
      '10': 'notificationOptions'
    },
  ],
  '8': [
    {'1': '_activity_merge_time'},
    {'1': '_airing_notifications'},
  ],
};

/// Descriptor for `Viewer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List viewerDescriptor = $convert.base64Decode(
    'CgZWaWV3ZXISDgoCaWQYASABKAVSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWUSHQoKY3JlYXRlZF'
    '9hdBgDIAEoBVIJY3JlYXRlZEF0Ei8KBmF2YXRhchgEIAEoCzIXLmdvb2RhbmltZS5WaWV3ZXJB'
    'dmF0YXJSBmF2YXRhchIsChJhbmltZV9jdXN0b21fbGlzdHMYBSADKAlSEGFuaW1lQ3VzdG9tTG'
    'lzdHMSLAoSbWFuZ2FfY3VzdG9tX2xpc3RzGAYgAygJUhBtYW5nYUN1c3RvbUxpc3RzEjoKGXVu'
    'cmVhZF9ub3RpZmljYXRpb25fY291bnQYByABKAVSF3VucmVhZE5vdGlmaWNhdGlvbkNvdW50Ei'
    'UKDnRpdGxlX2xhbmd1YWdlGAggASgJUg10aXRsZUxhbmd1YWdlEi4KE3N0YWZmX25hbWVfbGFu'
    'Z3VhZ2UYCSABKAlSEXN0YWZmTmFtZUxhbmd1YWdlEjIKFWRpc3BsYXlfYWR1bHRfY29udGVudB'
    'gKIAEoCFITZGlzcGxheUFkdWx0Q29udGVudBJECh9pbmNsdWRlX2FkdWx0X2NvbnRlbnRfaW5f'
    'c2VhcmNoGAsgASgIUhtpbmNsdWRlQWR1bHRDb250ZW50SW5TZWFyY2gSOAoYZGlzcGxheV9hZH'
    'VsdF9hY3Rpdml0aWVzGAwgASgIUhZkaXNwbGF5QWR1bHRBY3Rpdml0aWVzEkMKHnJlc3RyaWN0'
    'X21lc3NhZ2VzX3RvX2ZvbGxvd2luZxgNIAEoCFIbcmVzdHJpY3RNZXNzYWdlc1RvRm9sbG93aW'
    '5nEhgKB3ByaXZhY3kYDiABKAlSB3ByaXZhY3kSGgoIdGltZXpvbmUYDyABKAlSCHRpbWV6b25l'
    'EjMKE2FjdGl2aXR5X21lcmdlX3RpbWUYECABKAVIAFIRYWN0aXZpdHlNZXJnZVRpbWWIAQESNg'
    'oUYWlyaW5nX25vdGlmaWNhdGlvbnMYESABKAhIAVITYWlyaW5nTm90aWZpY2F0aW9uc4gBARJQ'
    'ChRub3RpZmljYXRpb25fb3B0aW9ucxgSIAMoCzIdLmdvb2RhbmltZS5Ob3RpZmljYXRpb25PcH'
    'Rpb25SE25vdGlmaWNhdGlvbk9wdGlvbnNCFgoUX2FjdGl2aXR5X21lcmdlX3RpbWVCFwoVX2Fp'
    'cmluZ19ub3RpZmljYXRpb25z');
