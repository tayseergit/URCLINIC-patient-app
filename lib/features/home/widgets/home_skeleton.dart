import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';
import 'home_layout.dart';

/// Shimmer placeholder with the same layout as the loaded home screen.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: media.padding.top + AppSpacing.s24,
          bottom: media.padding.bottom + 84,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomePadded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s16,
                children: const [
                  _GreetingRow(),
                  ShimmerBox(height: AppSizes.controlH, radius: AppRadius.lg),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            const _Strip(
              itemWidth: 315,
              itemHeight: AppSizes.bannerH,
              count: 2,
              radius: AppRadius.lg,
            ),
            const SizedBox(height: AppSpacing.s24),
            const _SectionTitle(),
            const SizedBox(height: AppSpacing.s10),
            const _Strip(
              itemWidth: 240,
              itemHeight: 110,
              count: 2,
              radius: AppRadius.md,
            ),
            const SizedBox(height: AppSpacing.s24),
            const _SectionTitle(),
            const SizedBox(height: AppSpacing.s10),
            const _Strip(
              itemWidth: 68,
              itemHeight: 86,
              count: 4,
              radius: AppRadius.md,
            ),
            const SizedBox(height: AppSpacing.s24),
            const _SectionTitle(),
            const SizedBox(height: AppSpacing.s10),
            const HomePadded(child: _ClinicRows()),
          ],
        ),
      ),
    );
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      spacing: AppSpacing.s10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              ShimmerBox(width: 90, height: 14),
              ShimmerBox(width: 170, height: 26),
            ],
          ),
        ),
        ShimmerBox(width: 46, height: 46, circle: true),
        ShimmerBox(width: 46, height: 46, circle: true),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) =>
      const HomePadded(child: ShimmerBox(width: 120, height: 20));
}

class _Strip extends StatelessWidget {
  const _Strip({
    required this.itemWidth,
    required this.itemHeight,
    required this.count,
    required this.radius,
  });

  final double itemWidth;
  final double itemHeight;
  final int count;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return HomeHScroll(
      stretch: false,
      children: [
        for (var i = 0; i < count; i++)
          ShimmerBox(width: itemWidth, height: itemHeight, radius: radius),
      ],
    );
  }
}

class _ClinicRows extends StatelessWidget {
  const _ClinicRows();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s12),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  ShimmerBox(width: 70, height: 70, radius: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s8,
                      children: [
                        ShimmerBox(width: 150, height: 16),
                        ShimmerBox(width: 100, height: 12),
                        ShimmerBox(width: 70, height: 20, radius: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
