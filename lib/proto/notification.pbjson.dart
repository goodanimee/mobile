// This is a generated file - do not edit.
//
// Generated from notification.proto.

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

@$core.Deprecated('Use notificationThreadDescriptor instead')
const NotificationThread$json = {
  '1': 'NotificationThread',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'site_url', '3': 3, '4': 1, '5': 9, '10': 'siteUrl'},
  ],
};

/// Descriptor for `NotificationThread`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationThreadDescriptor = $convert.base64Decode(
    'ChJOb3RpZmljYXRpb25UaHJlYWQSDgoCaWQYASABKAVSAmlkEhQKBXRpdGxlGAIgASgJUgV0aX'
    'RsZRIZCghzaXRlX3VybBgDIAEoCVIHc2l0ZVVybA==');

@$core.Deprecated('Use notificationItemDescriptor instead')
const NotificationItem$json = {
  '1': 'NotificationItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 5, '10': 'createdAt'},
    {'1': 'context', '3': 4, '4': 1, '5': 9, '10': 'context'},
    {'1': 'contexts', '3': 5, '4': 3, '5': 9, '10': 'contexts'},
    {'1': 'reason', '3': 6, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'status', '3': 7, '4': 1, '5': 9, '10': 'status'},
    {'1': 'notes', '3': 8, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'episode', '3': 9, '4': 1, '5': 5, '10': 'episode'},
    {'1': 'pending', '3': 10, '4': 1, '5': 8, '10': 'pending'},
    {'1': 'user_id', '3': 11, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'activity_id', '3': 12, '4': 1, '5': 5, '10': 'activityId'},
    {'1': 'comment_id', '3': 13, '4': 1, '5': 5, '10': 'commentId'},
    {'1': 'thread_id', '3': 14, '4': 1, '5': 5, '10': 'threadId'},
    {'1': 'media_id', '3': 15, '4': 1, '5': 5, '10': 'mediaId'},
    {'1': 'anime_id', '3': 16, '4': 1, '5': 5, '10': 'animeId'},
    {'1': 'submitted_title', '3': 17, '4': 1, '5': 9, '10': 'submittedTitle'},
    {
      '1': 'deleted_media_title',
      '3': 18,
      '4': 1,
      '5': 9,
      '10': 'deletedMediaTitle'
    },
    {
      '1': 'deleted_media_titles',
      '3': 19,
      '4': 3,
      '5': 9,
      '10': 'deletedMediaTitles'
    },
    {
      '1': 'user',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.goodanime.UserActivityUser',
      '10': 'user'
    },
    {
      '1': 'media',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.goodanime.MediaMin',
      '10': 'media'
    },
    {
      '1': 'staff',
      '3': 22,
      '4': 1,
      '5': 11,
      '6': '.goodanime.StaffMin',
      '10': 'staff'
    },
    {
      '1': 'character',
      '3': 23,
      '4': 1,
      '5': 11,
      '6': '.goodanime.CharacterMin',
      '10': 'character'
    },
    {
      '1': 'thread',
      '3': 24,
      '4': 1,
      '5': 11,
      '6': '.goodanime.NotificationThread',
      '10': 'thread'
    },
    {'1': 'comment_site_url', '3': 25, '4': 1, '5': 9, '10': 'commentSiteUrl'},
  ],
};

/// Descriptor for `NotificationItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationItemDescriptor = $convert.base64Decode(
    'ChBOb3RpZmljYXRpb25JdGVtEg4KAmlkGAEgASgFUgJpZBISCgR0eXBlGAIgASgJUgR0eXBlEh'
    '0KCmNyZWF0ZWRfYXQYAyABKAVSCWNyZWF0ZWRBdBIYCgdjb250ZXh0GAQgASgJUgdjb250ZXh0'
    'EhoKCGNvbnRleHRzGAUgAygJUghjb250ZXh0cxIWCgZyZWFzb24YBiABKAlSBnJlYXNvbhIWCg'
    'ZzdGF0dXMYByABKAlSBnN0YXR1cxIUCgVub3RlcxgIIAEoCVIFbm90ZXMSGAoHZXBpc29kZRgJ'
    'IAEoBVIHZXBpc29kZRIYCgdwZW5kaW5nGAogASgIUgdwZW5kaW5nEhcKB3VzZXJfaWQYCyABKA'
    'VSBnVzZXJJZBIfCgthY3Rpdml0eV9pZBgMIAEoBVIKYWN0aXZpdHlJZBIdCgpjb21tZW50X2lk'
    'GA0gASgFUgljb21tZW50SWQSGwoJdGhyZWFkX2lkGA4gASgFUgh0aHJlYWRJZBIZCghtZWRpYV'
    '9pZBgPIAEoBVIHbWVkaWFJZBIZCghhbmltZV9pZBgQIAEoBVIHYW5pbWVJZBInCg9zdWJtaXR0'
    'ZWRfdGl0bGUYESABKAlSDnN1Ym1pdHRlZFRpdGxlEi4KE2RlbGV0ZWRfbWVkaWFfdGl0bGUYEi'
    'ABKAlSEWRlbGV0ZWRNZWRpYVRpdGxlEjAKFGRlbGV0ZWRfbWVkaWFfdGl0bGVzGBMgAygJUhJk'
    'ZWxldGVkTWVkaWFUaXRsZXMSLwoEdXNlchgUIAEoCzIbLmdvb2RhbmltZS5Vc2VyQWN0aXZpdH'
    'lVc2VyUgR1c2VyEikKBW1lZGlhGBUgASgLMhMuZ29vZGFuaW1lLk1lZGlhTWluUgVtZWRpYRIp'
    'CgVzdGFmZhgWIAEoCzITLmdvb2RhbmltZS5TdGFmZk1pblIFc3RhZmYSNQoJY2hhcmFjdGVyGB'
    'cgASgLMhcuZ29vZGFuaW1lLkNoYXJhY3Rlck1pblIJY2hhcmFjdGVyEjUKBnRocmVhZBgYIAEo'
    'CzIdLmdvb2RhbmltZS5Ob3RpZmljYXRpb25UaHJlYWRSBnRocmVhZBIoChBjb21tZW50X3NpdG'
    'VfdXJsGBkgASgJUg5jb21tZW50U2l0ZVVybA==');
