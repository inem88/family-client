import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vocechat_client/l10n/gen_l10n/app_localizations.dart';
import 'package:vocechat_client/app.dart';
import 'package:vocechat_client/ui/app_colors.dart';
import 'package:vocechat_client/ui/app_text_styles.dart';
import 'package:vocechat_client/ui/settings/app_update_presentation.dart';
import 'package:vocechat_client/ui/settings/child_pages/settings_changelog_page.dart';
import 'package:vocechat_client/ui/widgets/app_icon.dart';
import 'package:vocechat_client/ui/widgets/banner_tile/banner_tile.dart';
import 'package:vocechat_client/ui/widgets/banner_tile/banner_tile_group.dart';
import 'package:vocechat_client/services/app_update_service.dart';

class SettingsAboutPage extends StatelessWidget {
  final ValueNotifier<bool> _isCheckingUpdates = ValueNotifier(false);
  final ValueNotifier<bool> _isFetchingLog = ValueNotifier(false);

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
    ]);
  }

  Future<String> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  void _checkUpdates(BuildContext context) async {
    _isCheckingUpdates.value = true;

    final result = await AppUpdateService.checkForUpdates();

    if (!context.mounted) {
      _isCheckingUpdates.value = false;
      return;
    }

    switch (result) {
      case AppUpdateUpToDate():
        AppUpdatePresentation.showUpToDate(context);
      case AppUpdateNetworkError():
        AppUpdatePresentation.showNetworkError(context);
      case AppUpdateSideloadAvailable(:final version, :final apkUrl):
        await AppUpdatePresentation.showSideloadUpdateDialog(
            context, version, apkUrl);
      case AppUpdateStoreOrWebAvailable(:final latestVersion):
        AppUpdatePresentation.showStoreUpdateDialog(context, latestVersion);
    }

    _isCheckingUpdates.value = false;
  }

  void _goToChangelog(BuildContext context) async {
    _isFetchingLog.value = true;

    try {
      await AppUpdateService.getChangeLog().then((value) {
        if (!context.mounted) return;
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => SettingsChangelogPage(changeLog: value)));
      });
    } catch (e) {
      App.logger.severe(e);
    }

    _isFetchingLog.value = false;
  }
}
