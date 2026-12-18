import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the profile tab.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s16,
      children: const [
        _Block(
          child: Row(
            spacing: AppSpacing.s14,
            children: [
              ShimmerBox(width: 52, height: 52),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s10,
                  children: [
                    ShimmerBox(width: 140, height: 16),
                    ShimmerBox(width: 190, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Block(rows: 5),
        _Block(rows: 3),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({this.child, this.rows = 0});

  final Widget? child;
  final int rows;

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
      child: AppShimmer(
        child:
            child ??
            Column(
              spacing: AppSpacing.s16,
              children: [
                for (var i = 0; i < rows; i++)
                  const ShimmerBox(width: double.infinity, height: 16),
              ],
            ),
      ),
    );
  }
}
