import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the notification rows.
class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: AppShimmer(
        child: Column(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  indent: AppSpacing.s14,
                  endIndent: AppSpacing.s14,
                  color: AppColors.divider,
                ),
              const Padding(
                padding: EdgeInsets.all(AppSpacing.s14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s8,
                  children: [
                    ShimmerBox(width: 140, height: 14),
                    ShimmerBox(width: double.infinity, height: 12),
                    ShimmerBox(width: 90, height: 10),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
