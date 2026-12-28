import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'components/feedback/feedback.dart';
import 'pages/home/page.dart';
import 'services/app_settings_service.dart';
import 'services/cache/cache.dart';
import 'services/diagnostics/diagnostics.dart';
import 'services/notification_poll_service.dart';
import 'services/system_settings_platform.dart';
import 'services/update_service.dart';
import 'theme/theme.dart';
import 'utils/app_navigation.dart';

bool _errorHandlersInstalled = false;
final Map<String, DateTime> _lastFlutterErrorAt = <String, DateTime>{};
const Duration _flutterErrorSyncCooldown = Duration(seconds: 5);
const int _maxTrackedFlutterErrors = 64;

void _installErrorHandlers() {
  if (_errorHandlersInstalled) return;
  _errorHandlersInstalled = true;

  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    final now = DateTime.now();
    final previous = _lastFlutterErrorAt[message];
    final shouldLogSync =
        previous == null ||
        now.difference(previous) >= _flutterErrorSyncCooldown;
    if (shouldLogSync) {
      if (_lastFlutterErrorAt.length >= _maxTrackedFlutterErrors) {
        _lastFlutterErrorAt.clear();
      }
      _lastFlutterErrorAt[message] = now;
      LogService.logSync(
        level: LogLevel.error,
        category: LogCategory.error,
        event: 'flutter_error',
        error: message,
        data: {
          if (details.library != null) 'library': details.library,
          if (details.context != null) 'context': details.context.toString(),
          if (details.stack != null) 'stack': details.stack.toString(),
        },
      );
    }
    previousFlutterError?.call(details);
  };

  final previousPlatformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    LogService.logSync(
      level: LogLevel.error,
      category: LogCategory.error,
      event: 'unhandled_async_error',
      error: error.toString(),
      data: {'stack': stack.toString()},
    );
    return previousPlatformError?.call(error, stack) ?? false;
  };
}

Future<Map<String, dynamic>> _buildDiagnosticsContext() async {
  final context = <String, dynamic>{
    'buildMode': kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug',
    'platform': Platform.operatingSystem,
  };

  try {
    final version = await UpdateService.getCurrentVersion();
    if (version.isNotEmpty) {
      context['appVersion'] = version;
    }
  } catch (_) {}

  try {
    final device = await SystemSettingsPlatform.getDeviceInfo();
    if (device != null && device.isNotEmpty) {
      context['device'] = device;
    }
  } catch (_) {}

  try {
    context['displaySize'] = AppSettingsService.displaySize.value.name;
    context['handedness'] = AppSettingsService.handedness.value.name;
    context['titleLanguage'] = AppSettingsService.titleLanguage.value.name;
    context['staffNameLanguage'] =
        AppSettingsService.staffNameLanguage.value.name;
    context['displayAdultContent'] =
        AppSettingsService.displayAdultContent.value;
    context['includeAdultContentInSearch'] =
        AppSettingsService.includeAdultContentInSearch.value;
    context['displayAdultActivities'] =
        AppSettingsService.displayAdultActivities.value;
    context['includeAdultContentInDiscover'] =
        AppSettingsService.includeAdultContentInDiscover.value;
    context['pushNotificationsEnabled'] =
        AppSettingsService.pushNotificationsEnabled.value;
    context['defaultLaunchTab'] =
        AppSettingsService.defaultLaunchTab.value.name;
  } catch (_) {}

  return context;
}

/// Background isolate entrypoint for periodic notification checks.
@pragma('vm:entry-point')
Future<void> notificationBackgroundEntrypoint() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();
  LogService.contextProvider = _buildDiagnosticsContext;
  await LogService.init(source: LogSource.background);
  await AppSettingsService.load();
  try {
    await NotificationPollService.runBackgroundPoll();
  } finally {
    await LogService.flush();
  }
}

Future<void> _logAppStartAsync() async {
  final data = await _buildDiagnosticsContext();
  LogService.log(
    level: LogLevel.info,
    category: LogCategory.lifecycle,
    event: 'app_start',
    data: data,
  );
}

/// Application entry point
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();
  LogService.contextProvider = _buildDiagnosticsContext;
  await Future.wait([
    LogService.init(),
    dotenv.load(),
    AppSettingsService.load(),
  ]);
  DiagnosticsNavigatorObserver.instance.attachTabListener();
  unawaited(_logAppStartAsync());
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
class MyApp extends StatefulWidget {
  /// Creates the root application widget
  const MyApp({super.key});

  /// Creates the mutable state for [MyApp].
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didHaveMemoryPressure() {
    PaintingBinding.instance.imageCache.clear();
    PreviewCacheService.clearMemoryCache();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: state.name,
      );
    }
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused) {
      unawaited(LogService.pruneExpired());
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(LogService.flush());
    }
  }

  /// Builds the main material application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoodAnime',
      debugShowCheckedModeBanner: false,
      navigatorKey: AppNavigation.navigatorKey,
      navigatorObservers: [DiagnosticsNavigatorObserver.instance],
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
        return MaterialPageRoute(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const HomePage(),
        );
      },
    );
  }
}
