import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vocechat_client/app.dart';
import 'package:vocechat_client/app_consts.dart';
import 'package:vocechat_client/ui/settings/changelog_models.dart/change_log.dart';

/// Result of [AppUpdateService.checkForUpdates] (no UI).
sealed class AppUpdateCheckResult {
  const AppUpdateCheckResult();
}

class AppUpdateUpToDate extends AppUpdateCheckResult {
  const AppUpdateUpToDate();
}

class AppUpdateNetworkError extends AppUpdateCheckResult {
  const AppUpdateNetworkError();
}

/// Sideload APK (custom manifest on Android).
class AppUpdateSideloadAvailable extends AppUpdateCheckResult {
  const AppUpdateSideloadAvailable({
    required this.version,
    required this.apkUrl,
  });

  final String version;
  final String apkUrl;
}

/// iOS / Play Store / site (changelog path).
class AppUpdateStoreOrWebAvailable extends AppUpdateCheckResult {
  const AppUpdateStoreOrWebAvailable({required this.latestVersion});

  final String latestVersion;
}

class AppUpdateService {
  AppUpdateService._();

  static const _changelogUrl = 'https://vocechat.s3.amazonaws.com/changelog.json';

  static Future<String> get localVersionString async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  /// Same logic as the About page: Android manifest first, else changelog.json.
  static Future<AppUpdateCheckResult> checkForUpdates() async {
    if (Platform.isAndroid) {
      final manifest = await _fetchCustomUpdateManifest();
      if (manifest != null) {
        final newer = await _isRemoteBuildNewerThanLocal(manifest);
        if (newer) {
          final dl = await _resolveApkDownloadUrl(manifest);
          if (dl != null && dl.isNotEmpty) {
            return AppUpdateSideloadAvailable(
              version: manifest.version,
              apkUrl: dl,
            );
          }
          return const AppUpdateNetworkError();
        }
        return const AppUpdateUpToDate();
      }
    }

    final changeLog = await _getChangeLog();
    if (changeLog == null) {
      return const AppUpdateNetworkError();
    }

    final latestVersion = changeLog.latest.version;
    final localVersion = await localVersionString;

    if (latestVersion.compareTo(localVersion) > 0) {
      return AppUpdateStoreOrWebAvailable(latestVersion: latestVersion);
    }
    return const AppUpdateUpToDate();
  }

  static Future<CustomUpdateManifest?> _fetchCustomUpdateManifest() async {
    try {
      final res = await http.get(Uri.parse(kAndroidUpdateManifestUrl));
      if (res.statusCode != 200) return null;
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      final version = map['version']?.toString().trim();
      if (version == null || version.isEmpty) return null;

      final urlRaw = map['url']?.toString().trim();
      Map<String, String>? urlsByAbi;
      final urlsRaw = map['urls'];
      if (urlsRaw is Map) {
        final out = <String, String>{};
        for (final e in urlsRaw.entries) {
          final v = e.value?.toString().trim();
          if (v != null && v.isNotEmpty) {
            out[e.key.toString()] = v;
          }
        }
        if (out.isNotEmpty) urlsByAbi = out;
      }

      final hasUrl = urlRaw != null && urlRaw.isNotEmpty;
      if (!hasUrl && (urlsByAbi == null || urlsByAbi.isEmpty)) {
        return null;
      }

      final codeRaw = map['version_code'] ?? map['versionCode'];
      int? versionCode;
      if (codeRaw is int) {
        versionCode = codeRaw;
      } else if (codeRaw is String) {
        versionCode = int.tryParse(codeRaw);
      }
      return CustomUpdateManifest(
        version: version,
        apkUrl: hasUrl ? urlRaw : null,
        urlsByAbi: urlsByAbi,
        versionCode: versionCode,
      );
    } catch (e) {
      App.logger.severe(e);
      return null;
    }
  }

  static Future<String?> _resolveApkDownloadUrl(CustomUpdateManifest m) async {
    if (Platform.isAndroid &&
        m.urlsByAbi != null &&
        m.urlsByAbi!.isNotEmpty) {
      try {
        final android = await DeviceInfoPlugin().androidInfo;
        for (final abi in android.supportedAbis) {
          final key = abi.trim();
          if (key.isEmpty) continue;
          final u = m.urlsByAbi![key];
          if (u != null && u.isNotEmpty) return u;
        }
      } catch (e) {
        App.logger.severe(e);
      }
    }
    if (m.apkUrl != null && m.apkUrl!.isNotEmpty) return m.apkUrl;
    if (m.urlsByAbi != null) {
      for (final u in m.urlsByAbi!.values) {
        if (u.isNotEmpty) return u;
      }
    }
    return null;
  }

  static Future<bool> _isRemoteBuildNewerThanLocal(
    CustomUpdateManifest m,
  ) async {
    final info = await PackageInfo.fromPlatform();
    final cmp = _compareSemverLike(m.version, info.version);
    if (cmp > 0) return true;
    if (cmp < 0) return false;
    final localBuild = int.tryParse(info.buildNumber) ?? 0;
    if (m.versionCode != null) {
      return m.versionCode! > localBuild;
    }
    return false;
  }

  static int _compareSemverLike(String a, String b) {
    final pa = _versionCoreToInts(a);
    final pb = _versionCoreToInts(b);
    final n = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  static List<int> _versionCoreToInts(String s) {
    final core = s.split('+').first.trim();
    return core.split('.').map((e) => int.tryParse(e.trim()) ?? 0).toList();
  }

  static Future<ChangeLog?> _getChangeLog() async {
    try {
      final res = await http.get(Uri.parse(_changelogUrl));
      return ChangeLog.fromJson(jsonDecode(res.body));
    } catch (e) {
      App.logger.severe(e);
    }
    return null;
  }

  /// For changelog page (same URL as update check fallbacks).
  static Future<ChangeLog?> getChangeLog() => _getChangeLog();
}

/// Parsed `app.json` for Android sideload updates.
class CustomUpdateManifest {
  const CustomUpdateManifest({
    required this.version,
    this.apkUrl,
    this.urlsByAbi,
    this.versionCode,
  });

  final String version;
  final String? apkUrl;
  final Map<String, String>? urlsByAbi;
  final int? versionCode;
}
