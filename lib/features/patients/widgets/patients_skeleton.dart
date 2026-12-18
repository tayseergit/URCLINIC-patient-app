import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the patients list.
class PatientsSkeleton extends StatelessWidget {
  const PatientsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: const [
          ShimmerBox(height: 56, radius: AppRadius.md),
          ShimmerBox(height: 56, radius: AppRadius.md),
          ShimmerBox(height: 56, radius: AppRadius.md),
        ],
      ),
    );
  }
}
