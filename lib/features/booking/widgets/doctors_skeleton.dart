import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the doctors list.
class DoctorsSkeleton extends StatelessWidget {
  const DoctorsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: const [
          ShimmerBox(height: 150, radius: AppRadius.lg),
          ShimmerBox(height: 150, radius: AppRadius.lg),
          ShimmerBox(height: 150, radius: AppRadius.lg),
        ],
      ),
    );
  }
}
