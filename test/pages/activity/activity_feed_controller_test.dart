import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/pages/activity/utils/activity_feed_controller.dart';
import 'package:goodanime/services/activity_service.dart';
import 'package:goodanime/utils/app_navigation.dart';

/// Tests for [ActivityFeedController].
void main() {
  setUp(AppNavigation.resetToastThrottles);
  tearDown(AppNavigation.resetToastThrottles);

  UserActivity makeActivity({
    required int id,
    String type = 'TEXT',
    bool isLiked = false,
    int likeCount = 0,
    String textHtml = '<p>hello</p>',
    int? userId = 1,
    int? recipientId,
  }) {
    return UserActivity(
      id: id,
      type: type,
      isLiked: isLiked,
      likeCount: likeCount,
      textHtml: textHtml,
      user: userId != null
          ? UserActivityAuthor(id: userId, name: 'User$userId')
          : null,
      recipient: recipientId != null
          ? UserActivityAuthor(id: recipientId, name: 'User$recipientId')
          : null,
    );
  }

  group('ActivityFeedController', () {
    test('optimistically toggles like and rolls back on failure', () async {
      final deletedController = StreamController<int>.broadcast();
      final updatedController =
          StreamController<ActivityUpdateEvent>.broadcast();
      var mutatedCalls = 0;

      final controller = ActivityFeedController(
        initialPage: UserActivityPage(
          pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
          activities: [makeActivity(id: 10, likeCount: 4)],
        ),
        deletedStream: deletedController.stream,
        updatedStream: updatedController.stream,
        onItemsMutated: () => mutatedCalls++,
      );

      final completer = Completer<void>();
      Object? capturedError;

      final toggleFuture = controller.toggleLike(
        controller.activities.first,
        performToggle: (_) => completer.future,
        onError: (e) => capturedError = e,
      );

      expect(controller.isTogglingLike(10), isTrue);
      expect(controller.activities.first.isLiked, isTrue);
      expect(controller.activities.first.likeCount, 5);
      expect(mutatedCalls, 1);

      await controller.toggleLike(
        controller.activities.first,
        performToggle: (_) async => fail('Should not start duplicate toggle'),
      );

      completer.completeError(Exception('network error'));
      await toggleFuture;

      expect(controller.isTogglingLike(10), isFalse);
      expect(controller.activities.first.isLiked, isFalse);
      expect(controller.activities.first.likeCount, 4);
      expect(capturedError, isA<Exception>());
      expect(mutatedCalls, 2);

      var rateLimitNotified = false;
      await controller.toggleLike(
        controller.activities.first,
        performToggle: (_) async => throw const RateLimitException(10),
        onRateLimited: () => rateLimitNotified = true,
      );
      expect(rateLimitNotified, isTrue);
      expect(controller.activities.first.isLiked, isFalse);
      expect(controller.activities.first.likeCount, 4);

      controller.dispose();
      await deletedController.close();
      await updatedController.close();
    });

    test('synchronizes stream create, update, and delete events', () async {
      final deletedController = StreamController<int>.broadcast();
      final updatedController =
          StreamController<ActivityUpdateEvent>.broadcast();

      final controller = ActivityFeedController(
        initialPage: UserActivityPage(
          pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
          activities: [makeActivity(id: 1, textHtml: '<p>initial</p>')],
        ),
        deletedStream: deletedController.stream,
        updatedStream: updatedController.stream,
        shouldPrependStreamCreate: (event) =>
            event.activity.kind != UserActivityKind.message,
      );

      updatedController.add((
        activity: makeActivity(id: 1, textHtml: '<p>edited</p>'),
        isCreate: false,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.length, 1);
      expect(controller.activities.first.textHtml, '<p>edited</p>');

      updatedController.add((
        activity: makeActivity(id: 2, textHtml: '<p>new status</p>'),
        isCreate: true,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.map((a) => a.id).toList(), [2, 1]);

      updatedController.add((
        activity: makeActivity(id: 3, type: 'MESSAGE', textHtml: '<p>msg</p>'),
        isCreate: true,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.map((a) => a.id).toList(), [2, 1]);

      deletedController.add(1);
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.map((a) => a.id).toList(), [2]);

      controller.dispose();
      await deletedController.close();
      await updatedController.close();
    });

    test('prepends only activities matching active filter and scope', () async {
      final deletedController = StreamController<int>.broadcast();
      final updatedController =
          StreamController<ActivityUpdateEvent>.broadcast();
      var allowedType = 'TEXT';

      final controller = ActivityFeedController(
        initialPage: UserActivityPage(
          pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
          activities: [makeActivity(id: 10)],
        ),
        deletedStream: deletedController.stream,
        updatedStream: updatedController.stream,
        shouldAcceptStreamUpdate: (event) => event.activity.user?.id == 42,
        matchesPrependFilter: (activity) => activity.type == allowedType,
      );

      updatedController.add((
        activity: makeActivity(id: 11, userId: 99),
        isCreate: true,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.map((a) => a.id).toList(), [10]);

      updatedController.add((
        activity: makeActivity(id: 12, type: 'ANIME_LIST', userId: 42),
        isCreate: true,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.map((a) => a.id).toList(), [10]);

      allowedType = 'ANIME_LIST';
      updatedController.add((
        activity: makeActivity(id: 12, type: 'ANIME_LIST', userId: 42),
        isCreate: true,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(controller.activities.map((a) => a.id).toList(), [12, 10]);

      controller.dispose();
      await deletedController.close();
      await updatedController.close();
    });
  });
}
