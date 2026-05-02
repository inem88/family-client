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

    late File file;
    try {
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/vocechat_app_update.apk');
      if (await file.exists()) await file.delete();

      if (!context.mounted) return;

      final ok = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _ApkDownloadProgressDialog(
          url: url,
          targetPath: file.path,
          loc: loc,
        ),
      );

      if (ok != true) {
        if (ok == false && context.mounted) {
          messenger?.showSnackBar(
            SnackBar(content: Text(loc.aboutPageApkDownloadFailed)),
          );
          await SharedFuncs.appLaunchUrl(Uri.parse(url));
        }
        return;
      }

      if (!context.mounted) return;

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
      messenger?.showSnackBar(
        SnackBar(content: Text(loc.aboutPageApkDownloadFailed)),
      );
      await SharedFuncs.appLaunchUrl(Uri.parse(url));
    }
  }
}

class _ApkDownloadProgressDialog extends StatefulWidget {
  const _ApkDownloadProgressDialog({
    required this.url,
    required this.targetPath,
    required this.loc,
  });

  final String url;
  final String targetPath;
  final AppLocalizations loc;

  @override
  State<_ApkDownloadProgressDialog> createState() =>
      _ApkDownloadProgressDialogState();
}

class _ApkDownloadProgressDialogState extends State<_ApkDownloadProgressDialog> {
  double? _fraction;

  @override
  void initState() {
    super.initState();
    _download();
  }

  Future<void> _download() async {
    try {
      await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(minutes: 15),
        ),
      ).download(
        widget.url,
        widget.targetPath,
        options: Options(headers: {'User-Agent': 'VoceChat-Android'}),
        onReceiveProgress: (received, total) {
          if (!mounted) return;
          if (total <= 0) {
            setState(() => _fraction = null);
          } else {
            setState(() => _fraction = received / total);
          }
        },
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e, st) {
      App.logger.severe('$e\n$st');
      if (mounted) {
        Navigator.of(context).pop(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = _fraction != null
        ? (_fraction! * 100).round().clamp(0, 100)
        : null;

    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_fraction != null)
            LinearProgressIndicator(value: _fraction)
          else
            const LinearProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            pct != null
                ? widget.loc.aboutPageApkDownloadProgress(pct)
                : widget.loc.aboutPageApkDownloading,
          ),
        ],
      ),
    );
  }
}
