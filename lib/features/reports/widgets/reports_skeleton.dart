import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// One shimmer row, the size of a file chip: shown while the reports load
/// and while a file is uploading.
class ReportsSkeleton extends StatelessWidget {
  const ReportsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: ShimmerBox(height: AppSizes.controlH, radius: AppRadius.md),
    );
  }
}
