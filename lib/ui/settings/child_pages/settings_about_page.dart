import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:vocechat_client/l10n/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vocechat_client/app.dart';
import 'package:vocechat_client/app_consts.dart';
import 'package:vocechat_client/shared_funcs.dart';
import 'package:vocechat_client/ui/app_alert_dialog.dart';
import 'package:vocechat_client/ui/app_colors.dart';
import 'package:vocechat_client/ui/app_text_styles.dart';
import 'package:vocechat_client/ui/settings/changelog_models.dart/change_log.dart';
import 'package:vocechat_client/ui/settings/child_pages/settings_changelog_page.dart';
import 'package:vocechat_client/ui/widgets/app_icon.dart';
import 'package:vocechat_client/ui/widgets/banner_tile/banner_tile.dart';
import 'package:vocechat_client/ui/widgets/banner_tile/banner_tile_group.dart';
import 'package:vocechat_client/services/android_apk_installer.dart';

class SettingsAboutPage extends StatelessWidget {
  final ValueNotifier<bool> _isCheckingUpdates = ValueNotifier(false);
  final ValueNotifier<bool> _isFetchingLog = ValueNotifier(false);

  final appStoreUrl = "https://apps.apple.com/app/vocechat/id1631779678";
  final googlePlayUrl =
      "https://play.app.goo.gl/?link=https://play.google.com/store/apps/details?id=com.privoce.vocechatclient";
  final vocechatUrl = "https://voce.chat/";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.barBg,
        centerTitle: true,
        title: Text(AppLocalizations.of(context)!.aboutPageTitle,
            style: AppTextStyles.titleLarge,
            overflow: TextOverflow.ellipsis,
            maxLines: 1),
        leading: CupertinoButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios_new, color: AppColors.grey97)),
      ),
      body: SafeArea(child: _buildBody(context)),
      bottomNavigationBar: SafeArea(
          child: Text(
        AppLocalizations.of(context)!.aboutPageCopyRight,
        textAlign: TextAlign.center,
      )),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        AppIcon(),
        SizedBox(height: 16),
        _buildAppInfo(),
        SizedBox(height: 32),
        _buildActions(context)
      ],
    );
  }

  Widget _buildAppInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("VoceChat", style: AppTextStyles.titleLarge),
        FutureBuilder<String>(
            future: _getAppVersion(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Text(
                    "${AppLocalizations.of(context)!.version}: ${snapshot.data!}",
                    style: AppTextStyles.labelMedium);
              } else {
                return SizedBox.shrink();
              }
            })
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return BannerTileGroup(bannerTileList: [
      BannerTile(
        title: AppLocalizations.of(context)!.aboutPageCheckUpdates,
        titleWidget: ValueListenableBuilder<bool>(
          valueListenable: _isCheckingUpdates,
          builder: (context, value, child) {
            if (value) {
              return CupertinoActivityIndicator();
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        onTap: () {
          _checkUpdates(context);
        },
      ),
      BannerTile(
        title: AppLocalizations.of(context)!.aboutPageChangeLog,
        titleWidget: ValueListenableBuilder<bool>(
          valueListenable: _isFetchingLog,
          builder: (context, value, child) {
            if (value) {
              return CupertinoActivityIndicator();
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        onTap: () {
          _goToChangelog(context);
        },
      ),
      // BannerTile(
      //   title: AppLocalizations.of(context)!.aboutPageChangeLog,
      //   onTap: (() => _goToChangelog(context)),
      // )
    ]);
  }

  Future<String> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String version = packageInfo.version;
    // String buildNumber = packageInfo.buildNumber;
    // return version + "($buildNumber)";
    return version;
  }

  void _checkUpdates(BuildContext context) async {
    _isCheckingUpdates.value = true;

    if (Platform.isAndroid) {
      final manifest = await _fetchCustomUpdateManifest();
      if (!context.mounted) {
        _isCheckingUpdates.value = false;
        return;
      }
      if (manifest != null) {
        final newer = await _isRemoteBuildNewerThanLocal(manifest);
        if (!context.mounted) {
          _isCheckingUpdates.value = false;
          return;
        }
        if (newer) {
          final dl = await _resolveApkDownloadUrl(manifest);
          if (!context.mounted) {
            _isCheckingUpdates.value = false;
            return;
          }
          if (dl == null || dl.isEmpty) {
            _showNetworkError(context);
            _isCheckingUpdates.value = false;
            return;
          }
          _showSideloadUpdate(context, manifest.version, dl);
          _isCheckingUpdates.value = false;
          return;
        }
        _showUpToDate(context);
        _isCheckingUpdates.value = false;
        return;
      }
    }

    final changeLog = await _getChangeLog();

    if (!context.mounted) {
      _isCheckingUpdates.value = false;
      return;
    }

    if (changeLog == null) {
      _showNetworkError(context);
      _isCheckingUpdates.value = false;
      return;
    }

    final latestVersion = changeLog.latest.version;
    final localVersion = await _getAppVersion();

    if (!context.mounted) {
      _isCheckingUpdates.value = false;
      return;
    }

    if (latestVersion.compareTo(localVersion) > 0) {
      _showUpdates(context, latestVersion);
    } else {
      _showUpToDate(context);
    }

    _isCheckingUpdates.value = false;
  }

  /// Optional `version_code` / `versionCode`; optional `urls` per ABI (split APK).
  Future<_CustomUpdateManifest?> _fetchCustomUpdateManifest() async {
    try {
      final res =
          await http.get(Uri.parse(kAndroidUpdateManifestUrl));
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
      return _CustomUpdateManifest(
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

  Future<String?> _resolveApkDownloadUrl(_CustomUpdateManifest m) async {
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

  Future<bool> _isRemoteBuildNewerThanLocal(_CustomUpdateManifest m) async {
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

  /// Compares dotted numeric segments (optionally with +build suffix on either side).
  int _compareSemverLike(String a, String b) {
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

  List<int> _versionCoreToInts(String s) {
    final core = s.split('+').first.trim();
    return core
        .split('.')
        .map((e) => int.tryParse(e.trim()) ?? 0)
        .toList();
  }

  void _showSideloadUpdate(
      BuildContext context, String remoteVersion, String apkUrl) {
    final loc = AppLocalizations.of(context)!;
    showAppAlert(
        context: context,
        title: loc.aboutPageSideloadUpdateTitle,
        content: loc.aboutPageSideloadUpdateContent(remoteVersion),
        actions: [
          AppAlertDialogAction(
              text: loc.download,
              action: () {
                final navCtx = context;
                Navigator.of(context).pop();
                Future.microtask(() async {
                  if (!navCtx.mounted) return;
                  if (Platform.isAndroid) {
                    await AndroidApkInstaller.downloadAndOpen(navCtx, apkUrl);
                  } else {
                    await SharedFuncs.appLaunchUrl(Uri.parse(apkUrl));
                  }
                });
              }),
          AppAlertDialogAction(
              text: loc.cancel,
              action: () => Navigator.of(context).pop()),
        ]);
  }

  void _goToChangelog(BuildContext context) async {
    _isFetchingLog.value = true;

    try {
      await _getChangeLog().then((value) => Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => SettingsChangelogPage(changeLog: value))));
    } catch (e) {
      App.logger.severe(e);
    }

    _isFetchingLog.value = false;
  }

  Future<ChangeLog?> _getChangeLog() async {
    try {
      const logUrl = "https://vocechat.s3.amazonaws.com/changelog.json";
      final res = await http.get(Uri.parse(logUrl));
      return ChangeLog.fromJson(jsonDecode(res.body));
    } catch (e) {
      App.logger.severe(e);
    }
    return null;
  }

  void _showNetworkError(BuildContext context) {
    showAppAlert(
        context: context,
        title: AppLocalizations.of(context)!.settingsAboutPageNetworkError,
        content:
            AppLocalizations.of(context)!.settingsAboutPageNetworkErrorContent,
        actions: [
          AppAlertDialogAction(
              text: AppLocalizations.of(context)!.ok,
              action: () => Navigator.of(context).pop())
        ]);
  }

  void _showUpdates(BuildContext context, String latestVersionNum) {
    List<AppAlertDialogAction> actions = [];
    if (Platform.isIOS) {
      actions.add(AppAlertDialogAction(
          text: "App Store",
          action: (() => SharedFuncs.appLaunchUrl(Uri.parse(appStoreUrl)))));
    } else if (Platform.isAndroid) {
      actions.addAll([
        AppAlertDialogAction(
            text: "Play Store",
            action: (() => SharedFuncs.appLaunchUrl(Uri.parse(googlePlayUrl)))),
        AppAlertDialogAction(
            text: "Voce.Chat",
            action: (() => SharedFuncs.appLaunchUrl(Uri.parse(vocechatUrl))))
      ]);
    }

    actions.add(AppAlertDialogAction(
        text: AppLocalizations.of(context)!.cancel,
        action: (() {
          Navigator.of(context).pop();
        })));

    showAppAlert(
        context: context,
        title: "Update Available",
        content:
            "A newer version $latestVersionNum is available. Please check first if your server version is up-to-date.",
        actions: actions);
  }

  void _showUpToDate(BuildContext context) {
    showAppAlert(
        context: context,
        title: AppLocalizations.of(context)!.aboutPageUpdateTitleUpToDate,
        content:
            AppLocalizations.of(context)!.aboutPageUpdateTitleUpToDateContent,
        actions: [
          AppAlertDialogAction(
              text: AppLocalizations.of(context)!.ok,
              action: (() {
                Navigator.of(context).pop();
              }))
        ]);
  }
}

class _CustomUpdateManifest {
  final String version;
  final String? apkUrl;
  final Map<String, String>? urlsByAbi;
  final int? versionCode;

  _CustomUpdateManifest({
    required this.version,
    this.apkUrl,
    this.urlsByAbi,
    this.versionCode,
  });
}
