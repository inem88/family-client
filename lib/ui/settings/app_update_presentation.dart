import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vocechat_client/app_consts.dart';
import 'package:vocechat_client/ui/app_colors.dart';
import 'package:vocechat_client/l10n/gen_l10n/app_localizations.dart';
import 'package:vocechat_client/services/android_apk_installer.dart';
import 'package:vocechat_client/shared_funcs.dart';
import 'package:vocechat_client/ui/app_alert_dialog.dart';

/// About / background: dialogs and snackbars for app updates.
class AppUpdatePresentation {
  AppUpdatePresentation._();

  static Future<void> showSideloadUpdateDialog(
    BuildContext context,
    String remoteVersion,
    String apkUrl,
  ) async {
    final loc = AppLocalizations.of(context)!;

    String? contentText;
    Widget? contentWidget;

    if (Platform.isAndroid) {
      final installStatus = await Permission.requestInstallPackages.status;
      if (!installStatus.isGranted) {
        contentWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(loc.aboutPageSideloadUpdateContent(remoteVersion)),
            const SizedBox(height: 14),
            Text(
              loc.aboutPageSideloadInstallPermissionHint,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.grey500,
              ),
            ),
          ],
        );
      } else {
        contentText = loc.aboutPageSideloadUpdateContent(remoteVersion);
      }
    } else {
      contentText = loc.aboutPageSideloadUpdateContent(remoteVersion);
    }

    if (!context.mounted) return;

    showAppAlert(
      context: context,
      title: loc.aboutPageSideloadUpdateTitle,
      content: contentText,
      contentWidget: contentWidget,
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
          },
        ),
        AppAlertDialogAction(
          text: loc.cancel,
          action: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  static void showStoreUpdateDialog(
    BuildContext context,
    String latestVersionNum,
  ) {
    List<AppAlertDialogAction> actions = [];
    if (Platform.isIOS) {
      actions.add(AppAlertDialogAction(
        text: 'App Store',
        action: () =>
            SharedFuncs.appLaunchUrl(Uri.parse(kIosAppStoreUrl)),
      ));
    } else if (Platform.isAndroid) {
      actions.addAll([
        AppAlertDialogAction(
          text: 'Play Store',
          action: () =>
              SharedFuncs.appLaunchUrl(Uri.parse(kAndroidGooglePlayUrl)),
        ),
        AppAlertDialogAction(
          text: 'Voce.Chat',
          action: () =>
              SharedFuncs.appLaunchUrl(Uri.parse(kVoceChatWebsiteUrl)),
        ),
      ]);
    }

    actions.add(AppAlertDialogAction(
      text: AppLocalizations.of(context)!.cancel,
      action: () => Navigator.of(context).pop(),
    ));

    showAppAlert(
      context: context,
      title: 'Update Available',
      content:
          'A newer version $latestVersionNum is available. Please check first if your server version is up-to-date.',
      actions: actions,
    );
  }

  static void showNetworkError(BuildContext context) {
    showAppAlert(
      context: context,
      title: AppLocalizations.of(context)!.settingsAboutPageNetworkError,
      content:
          AppLocalizations.of(context)!.settingsAboutPageNetworkErrorContent,
      actions: [
        AppAlertDialogAction(
          text: AppLocalizations.of(context)!.ok,
          action: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  static void showUpToDate(BuildContext context) {
    showAppAlert(
      context: context,
      title: AppLocalizations.of(context)!.aboutPageUpdateTitleUpToDate,
      content:
          AppLocalizations.of(context)!.aboutPageUpdateTitleUpToDateContent,
      actions: [
        AppAlertDialogAction(
          text: AppLocalizations.of(context)!.ok,
          action: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  /// Snackbar when a periodic check finds an update (tap opens full dialog).
  static void showBackgroundUpdateSnackBar(
    BuildContext context, {
    required String version,
    required bool sideload,
    String? apkUrl,
  }) {
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(loc.aboutPageBackgroundUpdateSnack(version)),
        action: SnackBarAction(
          label: loc.aboutPageBackgroundUpdateAction,
          onPressed: () {
            if (!context.mounted) return;
            if (sideload && apkUrl != null && apkUrl.isNotEmpty) {
              showSideloadUpdateDialog(context, version, apkUrl);
            } else {
              showStoreUpdateDialog(context, version);
            }
          },
        ),
      ),
    );
  }
}
