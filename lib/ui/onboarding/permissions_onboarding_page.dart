import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vocechat_client/ui/app_colors.dart';
import 'package:vocechat_client/ui/app_text_styles.dart';
import 'package:vocechat_client/l10n/gen_l10n/app_localizations.dart';

/// Один раз после входа: объяснение разрешений и запрос у системы.
class PermissionsOnboardingPage extends StatefulWidget {
  const PermissionsOnboardingPage({
    Key? key,
    required this.onFinished,
  }) : super(key: key);

  /// Saves completion flag and switches to main UI.
  final Future<void> Function() onFinished;

  @override
  State<PermissionsOnboardingPage> createState() =>
      _PermissionsOnboardingPageState();
}

class _PermissionsOnboardingPageState extends State<PermissionsOnboardingPage> {
  bool _busy = false;

  Future<void> _grantPermissions() async {
    setState(() => _busy = true);
    try {
      await Permission.camera.request();
      await Permission.microphone.request();
      await Permission.photos.request();
      await Permission.notification.request();
    } catch (e, st) {
      debugPrint('permissions onboarding: $e\n$st');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) await widget.onFinished();
  }

  Future<void> _skip() async {
    await widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.barBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                loc.permissionsOnboardingTitle,
                style: AppTextStyles.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                loc.permissionsOnboardingSubtitle,
                style: AppTextStyles.labelMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Tile(
                        icon: Icons.photo_camera_outlined,
                        title: loc.permissionsOnboardingCameraTitle,
                        body: loc.permissionsOnboardingCameraBody,
                      ),
                      _Tile(
                        icon: Icons.mic_none_outlined,
                        title: loc.permissionsOnboardingMicTitle,
                        body: loc.permissionsOnboardingMicBody,
                      ),
                      _Tile(
                        icon: Icons.photo_library_outlined,
                        title: loc.permissionsOnboardingPhotosTitle,
                        body: loc.permissionsOnboardingPhotosBody,
                      ),
                      _Tile(
                        icon: Icons.notifications_none_outlined,
                        title: loc.permissionsOnboardingNotificationsTitle,
                        body: loc.permissionsOnboardingNotificationsBody,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _busy ? null : _grantPermissions,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(loc.permissionsOnboardingGrantButton),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy ? null : _skip,
                child: Text(loc.permissionsOnboardingSkipButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        elevation: 0,
        shadowColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: AppColors.grey800),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: AppTextStyles.titleMedium),
                    const SizedBox(height: 6),
                    Text(body, style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.grey700,
                          height: 1.35,
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
