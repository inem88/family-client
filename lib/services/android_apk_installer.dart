import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vocechat_client/app.dart';
import 'package:vocechat_client/l10n/gen_l10n/app_localizations.dart';
import 'package:vocechat_client/shared_funcs.dart';

/// Загрузка APK и запрос экрана установки (Android). При ошибке — открытие URL в браузере.
class AndroidApkInstaller {
  AndroidApkInstaller._();

  static Future<void> downloadAndOpen(BuildContext context, String url) async {
    if (!Platform.isAndroid) {
      await SharedFuncs.appLaunchUrl(Uri.parse(url));
      return;
    }

    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(loc.aboutPageApkDownloading)),
          ],
        ),
      ),
    );

    late File file;
    try {
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/vocechat_app_update.apk');
      if (await file.exists()) await file.delete();

      await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(minutes: 15),
        ),
      ).download(
        url,
        file.path,
        options: Options(headers: {'User-Agent': 'VoceChat-Android'}),
      );

      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      final perm = await Permission.requestInstallPackages.request();
      if (!perm.isGranted) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(loc.aboutPageApkInstallBlocked),
            action: SnackBarAction(
              label: loc.goToSettings,
              onPressed: () async {
                await openAppSettings();
              },
            ),
          ),
        );
        await SharedFuncs.appLaunchUrl(Uri.parse(url));
        return;
      }

      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );

      if (result.type != ResultType.done) {
        App.logger.warning(
          'OpenFilex: ${result.type} ${result.message}',
        );
        messenger?.showSnackBar(
          SnackBar(content: Text(loc.aboutPageApkOpenBrowserFallback)),
        );
        await SharedFuncs.appLaunchUrl(Uri.parse(url));
      }
    } catch (e, st) {
      App.logger.severe('$e\n$st');
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      messenger?.showSnackBar(
        SnackBar(content: Text(loc.aboutPageApkDownloadFailed)),
      );
      await SharedFuncs.appLaunchUrl(Uri.parse(url));
    }
  }
}
