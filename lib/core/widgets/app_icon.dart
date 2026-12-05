import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_dimens.dart';

/// Line icon copied from the demo's inline SVGs (`.up-ic`:
/// 24x24 viewBox, no fill, round stroke 1.8, currentColor).
///
/// Add new icons to [AppIcons] by copying the inner SVG markup
/// (paths/circles/rects) from the demo HTML.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.markup, {
    super.key,
    this.size = AppSizes.icon,
    this.color,
    this.strokeWidth = 1.8,
    this.filled = false,
  });

  final String markup;
  final double size;
  final Color? color;
  final double strokeWidth;

  /// `.up-ic.fill`
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color!;
    final paint = filled
        ? 'fill="currentColor" stroke="none"'
        : 'fill="none" stroke="currentColor" stroke-width="$strokeWidth" '
            'stroke-linecap="round" stroke-linejoin="round"';
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" $paint>'
      '$markup</svg>',
      width: size,
      height: size,
      theme: SvgTheme(currentColor: c),
    );
  }
}

/// Icon markup from the demo. Keep names in English, add as screens are built.
abstract final class AppIcons {
  static const home = '<path d="M3 11 12 4l9 7v9h-6v-6H9v6H3z"/>';
  static const calendar =
      '<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M3 10h18M8 3v4M16 3v4"/>';
  static const user =
      '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>';
  // RTL "back" chevron points right; list "forward" chevron points left.
  static const back = '<path d="m9 6 6 6-6 6"/>';
  static const chevron = '<path d="m15 6-6 6 6 6"/>';
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const close = '<path d="M6 6l12 12M18 6 6 18"/>';
  static const file =
      '<path d="M14 3H6v18h12V7z"/><path d="M14 3v4h4M9 13h6M9 17h6"/>';
  static const search =
      '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>';
  static const map =
      '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2z"/><path d="M9 4v14M15 6v14"/>';
  static const bell =
      '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 20a2 2 0 0 0 4 0"/>';
  static const tooth =
      '<path d="M9 3C6.5 3 5 5 5 7.5c0 2 .8 3.2 1.2 5.5.5 3 .8 8 2.6 8 1.7 0 '
      '1.2-5 3.2-5s1.5 5 3.2 5c1.8 0 2.1-5 2.6-8 .4-2.3 1.2-3.5 1.2-5.5C19 5 '
      '17.5 3 15 3c-1.3 0-2 .7-3 .7S10.3 3 9 3z"/>';

  /// Use with `filled: true`.
  static const shield =
      '<path d="M12 2 4 5.5v6c0 5 3.4 8.6 8 10.5 4.6-1.9 8-5.5 8-10.5v-6z"/>';
  static const edit = '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="m13.5 6.5 4 4"/>';
  static const heart =
      '<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/>';
  static const users =
      '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c0-3.5 3-5.5 6.5-5.5s6.5 2 '
      '6.5 5.5"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14.8c2 .7 3.5 2.4 3.5 5.2"/>';
  static const settings =
      '<circle cx="12" cy="12" r="3"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 '
      '12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>';
  static const info =
      '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>';
  static const logout = '<path d="M10 4H5v16h5M14 8l4 4-4 4M18 12H9"/>';
}
