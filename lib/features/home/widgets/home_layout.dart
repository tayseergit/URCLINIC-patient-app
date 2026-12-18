import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';

/// Page side padding used by every home section.
class HomePadded extends StatelessWidget {
  const HomePadded({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
    child: child,
  );
}

/// Horizontal strip (`.up-scroll`), starting at the page padding.
/// Height follows the content; [stretch] gives items equal height.
class HomeHScroll extends StatelessWidget {
  const HomeHScroll({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.stretch = true,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: stretch
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: children,
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: padding.copyWith(left: AppSpacing.s16, right: AppSpacing.s16),
      child: stretch ? IntrinsicHeight(child: row) : row,
    );
  }
}
