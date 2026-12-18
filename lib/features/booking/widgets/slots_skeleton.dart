import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the period switch and time slots.
class SlotsSkeleton extends StatelessWidget {
  const SlotsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShimmerBox(width: 160, height: 44, radius: AppRadius.md),
          ),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - AppSpacing.s8 * 2) / 3;
              return Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (var i = 0; i < 6; i++)
                    ShimmerBox(width: w, height: 48, radius: AppRadius.sm),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
