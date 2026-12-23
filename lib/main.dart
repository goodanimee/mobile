import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'components/feedback/feedback.dart';
import 'pages/home/page.dart';
import 'services/app_settings_service.dart';
import 'services/notification_poll_service.dart';
import 'theme/theme.dart';
import 'utils/app_navigation.dart';

/// Background isolate entrypoint for periodic notification checks.
@pragma('vm:entry-point')
Future<void> notificationBackgroundEntrypoint() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettingsService.load();
  await NotificationPollService.runBackgroundPoll();
}

/// Application entry point
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await AppSettingsService.load();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: bgColor,
      systemNavigationBarColor: bgColor,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

/// Root widget of the application
class MyApp extends StatelessWidget {
  /// Creates the root application widget
  const MyApp({super.key});

  /// Builds the main material application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoodAnime',
      debugShowCheckedModeBanner: false,
      navigatorKey: AppNavigation.navigatorKey,
      theme: ThemeData(
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(surface: bgColor),
      ),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        final hostedChild = FloatingNotificationHost.builder(context, child);
        return ValueListenableBuilder<DisplaySize>(
          valueListenable: AppSettingsService.displaySize,
          builder: (context, size, innerChild) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: size == DisplaySize.normal
                  ? mediaQuery
                  : mediaQuery.copyWith(
                      textScaler: TextScaler.linear(
                        mediaQuery.textScaler.scale(1.0) * size.scaleFactor,
                      ),
                    ),
              child: innerChild!,
            );
          },
          child: hostedChild,
        );
      },
      home: const HomePage(),
      onUnknownRoute: (settings) {
        return MaterialPageRoute(builder: (_) => const HomePage());
      },
    );
  }
}
