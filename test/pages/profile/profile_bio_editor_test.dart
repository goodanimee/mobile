import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/activity/activity_composer_page.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/pages/profile/tabs/info_tab.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CacheStore.instance.resetForTesting();
    CacheStore.instance.disableDiskForTesting = true;
    UserService.resetForTesting();
    FloatingNotificationService.resetForTesting();
  });

  tearDown(() {
    CacheStore.instance.resetForTesting();
    UserService.resetForTesting();
    FloatingNotificationService.resetForTesting();
  });

  UserProfile sampleProfile({int id = 7, String about = 'Old bio'}) {
    return UserProfile(id: id, name: 'TestUser', about: about);
  }

  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  testWidgets(
    'ProfileInfoTab shows Edit Bio only when onBioUpdated is provided',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          ProfileInfoTab(
            profile: sampleProfile(),
            onOpenAnimeList: () {},
            onOpenMangaList: () {},
          ),
        ),
      );
      expect(find.byTooltip('Edit Bio'), findsNothing);

      await tester.pumpWidget(
        wrap(
          ProfileInfoTab(
            profile: sampleProfile(),
            onOpenAnimeList: () {},
            onOpenMangaList: () {},
            onBioUpdated: (_) {},
          ),
        ),
      );
      expect(find.byTooltip('Edit Bio'), findsOneWidget);
    },
  );

  testWidgets(
    'ActivityComposerPage bio mode pre-fills, previews, saves, and clears',
    (tester) async {
      final savedValues = <String?>[];
      String? poppedResult;

      UserService.updateUserOptionsOverride =
          ({
            String? titleLanguage,
            String? staffNameLanguage,
            bool? displayAdultContent,
            bool? includeAdultContentInSearch,
            bool? displayAdultActivities,
            bool? restrictMessagesToFollowing,
            String? timezone,
            int? activityMergeTime,
            bool? airingNotifications,
            Map<String, bool>? notificationOptions,
            String? about,
            required String token,
          }) async {
            savedValues.add(about);
            return UpdateUserOptionsResponse(about: about ?? '');
          };

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.push<String>(
                    context,
                    MaterialPageRoute<String>(
                      builder: (_) => const ActivityComposerPage(
                        mode: ActivityComposerMode.bio,
                        initialBio: 'Hello **world**',
                        userId: 7,
                        username: 'TestUser',
                      ),
                    ),
                  );
                },
                child: const Text('Open Editor'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Editor'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Bio'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Public'), findsNothing);
      expect(find.text('Private'), findsNothing);
      expect(find.textContaining('/ 5,000'), findsNothing);
      expect(find.text('Hello **world**'), findsOneWidget);

      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Updated bio');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(savedValues, ['Updated bio']);
      expect(poppedResult, 'Updated bio');

      await tester.tap(find.text('Open Editor'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(savedValues, ['Updated bio', '']);
      expect(poppedResult, '');
    },
  );

  testWidgets(
    'ActivityComposerPage bio mode stays open and shows error on failure',
    (tester) async {
      var attempts = 0;

      UserService.updateUserOptionsOverride =
          ({
            String? titleLanguage,
            String? staffNameLanguage,
            bool? displayAdultContent,
            bool? includeAdultContentInSearch,
            bool? displayAdultActivities,
            bool? restrictMessagesToFollowing,
            String? timezone,
            int? activityMergeTime,
            bool? airingNotifications,
            Map<String, bool>? notificationOptions,
            String? about,
            required String token,
          }) async {
            attempts++;
            if (attempts == 1) {
              throw Exception('boom');
            }
            return UpdateUserOptionsResponse(about: about ?? '');
          };

      await tester.pumpWidget(
        MaterialApp(
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.push<String>(
                    context,
                    MaterialPageRoute<String>(
                      builder: (_) => const ActivityComposerPage(
                        mode: ActivityComposerMode.bio,
                        initialBio: 'Initial',
                        userId: 7,
                        username: 'TestUser',
                      ),
                    ),
                  );
                },
                child: const Text('Open Editor'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Editor'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Bio'), findsOneWidget);
      expect(find.textContaining('Failed to save bio:'), findsOneWidget);

      FloatingNotificationService.clearAll();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('Edit Bio'), findsNothing);
    },
  );

  testWidgets(
    'ActivityComposerPage bio mode handles RateLimitException and AuthExpiredException',
    (tester) async {
      var callCount = 0;

      UserService.updateUserOptionsOverride =
          ({
            String? titleLanguage,
            String? staffNameLanguage,
            bool? displayAdultContent,
            bool? includeAdultContentInSearch,
            bool? displayAdultActivities,
            bool? restrictMessagesToFollowing,
            String? timezone,
            int? activityMergeTime,
            bool? airingNotifications,
            Map<String, bool>? notificationOptions,
            String? about,
            required String token,
          }) async {
            callCount++;
            if (callCount == 1) {
              throw const RateLimitException(10);
            }
            if (callCount == 2) {
              throw AuthExpiredException();
            }
            return UpdateUserOptionsResponse(about: about ?? '');
          };

      await tester.pumpWidget(
        MaterialApp(
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.push<String>(
                    context,
                    MaterialPageRoute<String>(
                      builder: (_) => const ActivityComposerPage(
                        mode: ActivityComposerMode.bio,
                        initialBio: 'Initial',
                        userId: 7,
                        username: 'TestUser',
                      ),
                    ),
                  );
                },
                child: const Text('Open Editor'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Editor'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Bio'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      FloatingNotificationService.clearAll();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Bio'), findsOneWidget);
      expect(
        find.text('Session expired. Please sign in again.'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);

      FloatingNotificationService.clearAll();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(callCount, 3);
      expect(find.text('Edit Bio'), findsNothing);
    },
  );

  testWidgets(
    'ProfileInfoTab Edit Bio saves through UserService override and invokes callback',
    (tester) async {
      String? sentAbout;
      String? callbackBio;

      UserService.updateUserOptionsOverride =
          ({
            String? titleLanguage,
            String? staffNameLanguage,
            bool? displayAdultContent,
            bool? includeAdultContentInSearch,
            bool? displayAdultActivities,
            bool? restrictMessagesToFollowing,
            String? timezone,
            int? activityMergeTime,
            bool? airingNotifications,
            Map<String, bool>? notificationOptions,
            String? about,
            required String token,
          }) async {
            sentAbout = about;
            return UpdateUserOptionsResponse(about: about ?? '');
          };

      final proto = sampleProfile().toProto();
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        proto,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        proto,
      );

      await tester.pumpWidget(
        wrap(
          ProfileInfoTab(
            profile: sampleProfile(),
            onOpenAnimeList: () {},
            onOpenMangaList: () {},
            onBioUpdated: (bio) => callbackBio = bio,
          ),
        ),
      );

      await tester.tap(find.byTooltip('Edit Bio'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Brand new bio');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(sentAbout, 'Brand new bio');
      expect(callbackBio, 'Brand new bio');
    },
  );

  testWidgets(
    'ProfilePage shows Edit Bio on self profile, updates and clears bio, and hides on other profile',
    (tester) async {
      UserService.updateUserOptionsOverride =
          ({
            String? titleLanguage,
            String? staffNameLanguage,
            bool? displayAdultContent,
            bool? includeAdultContentInSearch,
            bool? displayAdultActivities,
            bool? restrictMessagesToFollowing,
            String? timezone,
            int? activityMergeTime,
            bool? airingNotifications,
            Map<String, bool>? notificationOptions,
            String? about,
            required String token,
          }) async {
            return UpdateUserOptionsResponse(about: about ?? '');
          };

      await tester.pumpWidget(
        MaterialApp(
          home: ProfilePage(
            showFloatingNav: false,
            fetchViewerIdOverride: () async => 7,
            fetchProfileOverride:
                ({userId, username, forceRefresh = false}) async {
                  return sampleProfile(about: 'Initial self bio');
                },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit Bio'), findsOneWidget);
      expect(find.text('Initial self bio'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit Bio'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Updated self bio');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Updated self bio'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit Bio'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('No bio available.'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: ProfilePage(
            userId: 99,
            showFloatingNav: false,
            fetchViewerIdOverride: () async => 7,
            fetchProfileOverride:
                ({userId, username, forceRefresh = false}) async {
                  return sampleProfile(id: 99, about: 'Other user bio');
                },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit Bio'), findsNothing);
      expect(find.text('Other user bio'), findsOneWidget);
    },
  );
}
