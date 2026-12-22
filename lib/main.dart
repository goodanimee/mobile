import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/home/page.dart';
import 'services/app_settings_service.dart';
import 'theme/theme.dart';
import 'utils/app_navigation.dart';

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
      scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
      theme: ThemeData(
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(surface: bgColor),
      ),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return ValueListenableBuilder<DisplaySize>(
          valueListenable: AppSettingsService.displaySize,
          builder: (context, size, child) {
            if (size == DisplaySize.normal) {
              return child!;
            }
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(
                  mediaQuery.textScaler.scale(1.0) * size.scaleFactor,
                ),
              ),
              child: child!,
            );
          },
          child: child,
        );
      },
      home: const HomePage(),
      onUnknownRoute: (settings) {
        return MaterialPageRoute(builder: (_) => const HomePage());
      },
    );
  }
}
