import 'package:flutter/widgets.dart';

/// Swipeable pages whose height is the tallest child's natural height
/// (a plain PageView needs a fixed height, which clips text when the
/// font renders taller than expected).
class MeasuredPageView extends StatelessWidget {
  const MeasuredPageView({
    super.key,
    required this.children,
    this.onPageChanged,
    this.controller,
  });

  final List<Widget> children;
  final ValueChanged<int>? onPageChanged;
  final PageController? controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Invisible copies size the Stack to the tallest page.
        for (final c in children)
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: ExcludeSemantics(child: c),
          ),
        Positioned.fill(
          child: PageView(
            controller: controller,
            onPageChanged: onPageChanged,
            clipBehavior: Clip.none,
            children: children,
          ),
        ),
      ],
    );
  }
}
