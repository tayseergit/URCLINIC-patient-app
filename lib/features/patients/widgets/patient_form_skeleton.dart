import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the patient form.
class PatientFormSkeleton extends StatelessWidget {
  const PatientFormSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          const ShimmerBox(width: 160, height: 24),
          const SizedBox(height: AppSpacing.s24),
          for (var i = 0; i < 6; i++) ...[
            const ShimmerBox(width: 90, height: 14),
            const SizedBox(height: AppSpacing.s8),
            const ShimmerBox(height: AppSizes.controlH, radius: AppRadius.md),
            const SizedBox(height: AppSpacing.s16),
          ],
        ],
      ),
    );
  }
}
