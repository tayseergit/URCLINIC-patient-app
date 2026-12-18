import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the loaded clinic page.
class ClinicSkeleton extends StatelessWidget {
  const ClinicSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          const ShimmerBox(height: 210, radius: AppRadius.xl),
          const SizedBox(height: AppSpacing.s16),
          const ShimmerBox(width: 64, height: 64, circle: true),
          const SizedBox(height: AppSpacing.s12),
          const ShimmerBox(width: 200, height: 22),
          const SizedBox(height: AppSpacing.s8),
          const ShimmerBox(width: 120, height: 14),
          const SizedBox(height: AppSpacing.s16),
          Row(
            spacing: AppSpacing.s8,
            children: [
              for (var i = 0; i < 4; i++)
                const Expanded(
                  child: ShimmerBox(height: 64, radius: AppRadius.md),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          const ShimmerBox(width: 100, height: 18),
          const SizedBox(height: AppSpacing.s10),
          const ShimmerBox(height: 110, radius: AppRadius.md),
          const SizedBox(height: AppSpacing.s24),
          const ShimmerBox(width: 100, height: 18),
          const SizedBox(height: AppSpacing.s10),
          for (var i = 0; i < 3; i++) ...[
            const ShimmerBox(height: 72, radius: AppRadius.md),
            const SizedBox(height: AppSpacing.s10),
          ],
        ],
      ),
    );
  }
}
