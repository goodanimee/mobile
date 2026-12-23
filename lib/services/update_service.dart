import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/semver.dart';
import 'diagnostics/diagnostics.dart';

/// Outcome of a manual application update check.
enum UpdateCheckStatus {
  /// A newer release is available.
  updateAvailable,

  /// The installed version is already up to date.
  upToDate,

  /// The update check failed or could not resolve versions.
  failed,
}

/// Result returned by a manual application update check.
class UpdateCheckResult {
  /// Status of the update check.
  final UpdateCheckStatus status;

  /// Release metadata when [status] is [UpdateCheckStatus.updateAvailable].
  final ReleaseInfo? release;

  /// Creates a manual update check result.
  const UpdateCheckResult({required this.status, this.release});
}

/// Service for checking application updates via GitHub Releases.
class UpdateService {
  static const String _apiUrl =
      'https://api.github.com/repos/goodanimee/mobile/releases/latest';
  static const String _keyLastCheckAt = 'update_last_check_at';
  static const String _keySkippedTag = 'update_skipped_tag';
  static const Duration _checkInterval = Duration(hours: 24);

  /// Latest available release when newer than the installed version.
  static final ValueNotifier<ReleaseInfo?> availableUpdate =
      ValueNotifier<ReleaseInfo?>(null);

  /// Latest release version resolved during the most recent check.
  static final ValueNotifier<String?> latestCheckedVersion =
      ValueNotifier<String?>(null);

  static String? _cachedCurrentVersion;

  /// Optional test override for resolving the current app version.
  @visibleForTesting
  static Future<String> Function()? currentVersionOverride;

  /// Optional test override for HTTP GET requests.
  @visibleForTesting
  static Future<http.Response> Function(
    Uri uri, {
    Map<String, String>? headers,
  })?
  httpGetOverride;

  /// Returns the cached current app version string, loading it on first call.
  static Future<String> getCurrentVersion() async {
    final cached = _cachedCurrentVersion;
    if (cached != null) return cached;
    try {
      final version = currentVersionOverride != null
          ? await currentVersionOverride!()
          : (await PackageInfo.fromPlatform()).version;
      if (version.isNotEmpty) {
        _cachedCurrentVersion = version;
      }
      return version;
    } catch (_) {
      return '';
    }
  }

  static Future<UpdateCheckResult> _performUpdateCheck({
    required SharedPreferences prefs,
    required int now,
    required bool recordAttemptOnFailure,
  }) async {
    if (recordAttemptOnFailure) {
      await prefs.setInt(_keyLastCheckAt, now);
    }

    final sw = Stopwatch()..start();
    int? httpStatus;
    String? latestTag;
    String? errorMessage;
    var outcome = UpdateCheckStatus.failed;
    var level = LogLevel.error;

    try {
      final uri = Uri.parse(_apiUrl);
      const headers = {'Accept': 'application/vnd.github+json'};
      final response = httpGetOverride != null
          ? await httpGetOverride!(uri, headers: headers)
          : await http.get(uri, headers: headers);
      httpStatus = response.statusCode;

      if (response.statusCode != 200) {
        level = LogLevel.warn;
        errorMessage = 'HTTP ${response.statusCode}';
        return const UpdateCheckResult(status: UpdateCheckStatus.failed);
      }

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) {
        errorMessage = 'invalid_response_json';
        return const UpdateCheckResult(status: UpdateCheckStatus.failed);
      }

      final release = ReleaseInfo.fromJson(data);
      latestTag = release.tagName.isEmpty ? null : release.tagName;
      if (release.tagName.isEmpty) {
        errorMessage = 'empty_tag_name';
        return const UpdateCheckResult(status: UpdateCheckStatus.failed);
      }

      final versionStr = await getCurrentVersion();
      if (versionStr.isEmpty) {
        errorMessage = 'empty_current_version';
        return const UpdateCheckResult(status: UpdateCheckStatus.failed);
      }

      final currentVersion = SemVer.parse(versionStr);
      final latestVersion = SemVer.parse(release.tagName);
      latestCheckedVersion.value = latestVersion.toString();

      if (!recordAttemptOnFailure) {
        await prefs.setInt(_keyLastCheckAt, now);
      }

      if (latestVersion <= currentVersion) {
        availableUpdate.value = null;
        outcome = UpdateCheckStatus.upToDate;
        level = LogLevel.info;
        return const UpdateCheckResult(status: UpdateCheckStatus.upToDate);
      }

      availableUpdate.value = release;
      outcome = UpdateCheckStatus.updateAvailable;
      level = LogLevel.info;
      return UpdateCheckResult(
        status: UpdateCheckStatus.updateAvailable,
        release: release,
      );
    } catch (error) {
      errorMessage = error.toString();
      return const UpdateCheckResult(status: UpdateCheckStatus.failed);
    } finally {
      sw.stop();
      LogService.log(
        level: level,
        category: LogCategory.api,
        event: 'GitHubReleaseCheck',
        durationMs: sw.elapsedMilliseconds,
        data: {
          'httpStatus': ?httpStatus,
          'status': outcome.name,
          'latestTag': ?latestTag,
        },
        error: errorMessage,
      );
    }
  }

  /// Checks for a newer release, throttled to once every 24 hours.
  static Future<ReleaseInfo?> checkForUpdate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastCheckAt = prefs.getInt(_keyLastCheckAt);
      final now = DateTime.now().millisecondsSinceEpoch;

      if (lastCheckAt != null &&
          now - lastCheckAt < _checkInterval.inMilliseconds) {
        return null;
      }

      final result = await _performUpdateCheck(
        prefs: prefs,
        now: now,
        recordAttemptOnFailure: true,
      );
      final release = result.release;
      if (result.status != UpdateCheckStatus.updateAvailable ||
          release == null) {
        return null;
      }

      final skippedTag = prefs.getString(_keySkippedTag);
      if (skippedTag == release.tagName) {
        return null;
      }

      return release;
    } catch (_) {
      return null;
    }
  }

  /// Checks for a newer release immediately, bypassing throttle and skipped tags.
  static Future<UpdateCheckResult> checkForUpdateManually() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      return await _performUpdateCheck(
        prefs: prefs,
        now: now,
        recordAttemptOnFailure: false,
      );
    } catch (_) {
      return const UpdateCheckResult(status: UpdateCheckStatus.failed);
    }
  }

  /// Marks a release tag as skipped in local storage.
  static Future<void> skipRelease(String tagName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySkippedTag, tagName);
  }

  /// Resets cached state and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    availableUpdate.value = null;
    latestCheckedVersion.value = null;
    _cachedCurrentVersion = null;
    currentVersionOverride = null;
    httpGetOverride = null;
  }
}
