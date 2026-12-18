import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../data/models/home_feed.dart';
import 'home_widgets.dart';

/// Ad banners strip with page dots.
class HomeBanners extends StatefulWidget {
  const HomeBanners({super.key, required this.banners, required this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onTap;

  @override
  State<HomeBanners> createState() => _HomeBannersState();
}

class _HomeBannersState extends State<HomeBanners> {
  final _controller = ScrollController();
  int _index = 0;

  static const _step = 315 + AppSpacing.s12;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final i = (_controller.offset / _step).round().clamp(
        0,
        widget.banners.length - 1,
      );
      if (i != _index) setState(() => _index = i);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    return Column(
      spacing: AppSpacing.s10,
      children: [
        SizedBox(
          height: AppSizes.bannerH,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            itemCount: widget.banners.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s12),
            itemBuilder: (_, i) => HomeBannerCard(
              banner: widget.banners[i],
              onTap: () => widget.onTap(widget.banners[i]),
            ),
          ),
        ),
        PageDots(count: widget.banners.length, index: _index),
      ],
    );
  }
}
