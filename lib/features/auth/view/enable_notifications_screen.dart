import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/auth_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';

/// A6-Notifications. Both buttons go home (demo). No system permission
/// request yet: push notifications need the server.
class EnableNotificationsScreen extends StatelessWidget {
  const EnableNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = AuthLocalizations.of(context);
    void home() => context.go(AppRoutes.home);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s24,
          ),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.s14,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(
                        color: AppColors.blueSoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        AppIcons.bell,
                        size: 48,
                        strokeWidth: 1.6,
                        color: AppColors.blue,
                      ),
                    ),
                    Text(copy.enableNotifTitle, style: AppText.title),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text(
                        copy.enableNotifBody,
                        textAlign: TextAlign.center,
                        style: AppText.body.copyWith(
                          fontSize: 15,
                          height: 1.7,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppButton(copy.enableNotif, onPressed: home),
              const SizedBox(height: AppSpacing.s10),
              AppButton(
                copy.later,
                variant: AppButtonVariant.ghost,
                onPressed: home,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
