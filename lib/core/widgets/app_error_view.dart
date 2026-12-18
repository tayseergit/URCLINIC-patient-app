import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'app_surfaces.dart';

/// White card with a round icon, one line of text and a retry button.
/// [offline] = no internet connection; otherwise the unknown error.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.onRetry, this.offline = false});

  final VoidCallback onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s16,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.graySoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: AppIcon(
              offline ? AppIcons.wifiOff : AppIcons.alertCircle,
              size: 32,
              color: AppColors.muted,
            ),
          ),
          Text(
            offline
                ? context.l10n.errorViewOffline
                : context.l10n.errorViewUnknown,
            textAlign: TextAlign.center,
            style: AppText.body,
          ),
          AppButton(
            context.l10n.commonRetry,
            onPressed: onRetry,
            expand: false,
          ),
        ],
      ),
    );
  }
}
