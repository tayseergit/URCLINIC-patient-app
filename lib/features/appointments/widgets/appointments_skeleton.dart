import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the appointment cards.
class AppointmentsSkeleton extends StatelessWidget {
  const AppointmentsSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s12,
      children: [for (var i = 0; i < count; i++) const _SkeletonCard()],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      // The shimmer sits on the bars only, so the white card stays white.
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [
            ShimmerBox(width: 110, height: 12),
            ShimmerBox(width: double.infinity, height: 16),
            ShimmerBox(width: 190, height: 12),
            ShimmerBox(width: 100, height: 12),
          ],
        ),
      ),
    );
  }
}
