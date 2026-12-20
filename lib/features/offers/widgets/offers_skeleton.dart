import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the offers list: the filter and
/// sort chips, then a few coupon cards.
class OffersSkeleton extends StatelessWidget {
  const OffersSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s12,
      children: [
        const AppShimmer(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 96, height: 40, radius: AppRadius.pill),
              ShimmerBox(width: 140, height: 40, radius: AppRadius.pill),
            ],
          ),
        ),
        for (var i = 0; i < 4; i++) const _CouponBlock(),
      ],
    );
  }
}

class _CouponBlock extends StatelessWidget {
  const _CouponBlock();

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
            ShimmerBox(width: 60, height: 24),
            ShimmerBox(width: 180, height: 16),
            ShimmerBox(width: 140, height: 12),
          ],
        ),
      ),
    );
  }
}
