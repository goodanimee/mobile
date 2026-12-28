import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';

import '../utils/anilist_url_parser.dart';
import '../utils/app_navigation.dart';
import 'auth_service.dart';
import 'diagnostics/diagnostics.dart';
import 'floating_notification_service.dart';

/// Centralized service for handling cold-start and warm-start OS deep links.
class DeepLinkService {
  /// Singleton instance of [DeepLinkService].
  static final DeepLinkService instance = DeepLinkService._();

  DeepLinkService._();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  void Function(String token)? _onAuthenticated;
  bool _isInitialized = false;
  bool _isReady = false;
  Uri? _pendingUri;
  String? _handledInitialUri;

  /// Initializes the deep link listener and checks for an initial launch link.
  Future<void> init({
    required void Function(String token) onAuthenticated,
  }) async {
    _onAuthenticated = onAuthenticated;
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handledInitialUri = initialUri.toString();
        await _handleIncomingUri(initialUri);
      }
    } catch (err, stack) {
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.error,
        event: 'deep_link_initial_error',
        error: err.toString(),
        data: {'stack': stack.toString()},
      );
    }

    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        if (_handledInitialUri != null) {
          final handled = _handledInitialUri;
          _handledInitialUri = null;
          if (uri.toString() == handled) {
            return;
          }
        }
        _handleIncomingUri(uri);
      },
      onError: (Object err, StackTrace stack) {
        LogService.log(
          level: LogLevel.error,
          category: LogCategory.error,
          event: 'deep_link_stream_error',
          error: err.toString(),
          data: {'stack': stack.toString()},
        );
      },
    );
  }

  /// Marks authentication and initial caches as ready and flushes queued links.
  void markReady() {
    _isReady = true;
    final pending = _pendingUri;
    _pendingUri = null;
    if (pending != null) {
      _dispatchAnilistUri(pending);
    }
  }

  /// Marks the session as unauthenticated so incoming links are queued.
  void markUnauthenticated() {
    _isReady = false;
  }

  /// Cancels the active deep link stream subscription.
  void dispose() {
    _linkSubscription?.cancel();
    _linkSubscription = null;
    _isInitialized = false;
  }

  Future<void> _handleIncomingUri(Uri uri) async {
    if (uri.scheme == 'dev.thedrone7.goodanime' && uri.host == 'callback') {
      final params = uri.hasFragment
          ? Uri.splitQueryString(uri.fragment)
          : uri.queryParameters;

      final oauthError = params['error'];
      if (oauthError != null && oauthError.isNotEmpty) {
        LogService.log(
          level: LogLevel.error,
          category: LogCategory.error,
          event: 'oauth_callback_error',
          error: oauthError,
        );
        return;
      }

      final token = params['access_token'] ?? params['code'];
      if (token != null && token.isNotEmpty) {
        final rawExpiresIn = params['expires_in'] != null
            ? int.tryParse(params['expires_in']!)
            : null;
        final expiresIn = (rawExpiresIn != null && rawExpiresIn > 0)
            ? rawExpiresIn
            : null;

        await AuthService.saveToken(token, expiresInSeconds: expiresIn);
        _onAuthenticated?.call(token);
      } else {
        LogService.log(
          level: LogLevel.error,
          category: LogCategory.error,
          event: 'oauth_callback_missing_token',
        );
      }
      return;
    }

    if (!_isReady) {
      _pendingUri = uri;
      return;
    }

    _dispatchAnilistUri(uri);
  }

  void _dispatchAnilistUri(Uri uri) {
    final rawUrl = uri.toString();
    final target = AnilistUrlParser.parse(rawUrl);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (target != null) {
        AppNavigation.openAnilistTarget(target);
      } else {
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.route,
          event: 'deep_link_invalid',
          data: {'scheme': uri.scheme, 'host': uri.host, 'path': uri.path},
        );
        AppNavigation.showToast(
          'Invalid or unsupported AniList link.',
          tone: FloatingToastTone.error,
        );
      }
    });
  }
}
