import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the doctor details.
class DoctorSkeleton extends StatelessWidget {
  const DoctorSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: const [
          ShimmerBox(width: 180, height: 24),
          SizedBox(height: AppSpacing.s24),
          Center(
            child: ShimmerBox(width: 96, height: 96, radius: AppRadius.xl),
          ),
          SizedBox(height: AppSpacing.s12),
          Center(child: ShimmerBox(width: 160, height: 20)),
          SizedBox(height: AppSpacing.s8),
          Center(child: ShimmerBox(width: 120, height: 14)),
          SizedBox(height: AppSpacing.s24),
          ShimmerBox(height: 110, radius: AppRadius.lg),
          SizedBox(height: AppSpacing.s16),
          ShimmerBox(height: 80, radius: AppRadius.lg),
        ],
      ),
    );
  }
}
