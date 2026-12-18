import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the booking form.
class BookingSkeleton extends StatelessWidget {
  const BookingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          const ShimmerBox(width: 180, height: 24),
          const SizedBox(height: AppSpacing.s24),
          const ShimmerBox(width: 140, height: 20),
          const SizedBox(height: AppSpacing.s10),
          Row(
            spacing: AppSpacing.s8,
            children: [
              for (var i = 0; i < 5; i++)
                const ShimmerBox(width: 58, height: 78, radius: AppRadius.md),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          const ShimmerBox(width: 160, height: 44, radius: AppRadius.md),
          const SizedBox(height: AppSpacing.s12),
          const ShimmerBox(height: 48, radius: AppRadius.sm),
          const SizedBox(height: AppSpacing.s8),
          const ShimmerBox(height: 48, radius: AppRadius.sm),
        ],
      ),
    );
  }
}
