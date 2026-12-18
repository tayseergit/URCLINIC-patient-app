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
  static const edit =
      '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="m13.5 6.5 4 4"/>';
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
  static const eye =
      '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/>'
      '<circle cx="12" cy="12" r="3"/>';
  static const eyeOff =
      '<path d="m3 3 18 18"/><path d="M10.6 5.1Q11.3 5 12 5c6.5 0 10 7 10 7a17 '
      '17 0 0 1-3.2 4.1M6.6 6.6C3.9 8.4 2 12 2 12s3.5 7 10 7a9.7 9.7 0 0 0 '
      '5.4-1.6"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>';
  static const phone =
      '<rect x="7" y="2.5" width="10" height="19" rx="2.5"/><path d="M11 18.5h2"/>';

  /// Home header bell (slightly different shape from [bell]).
  static const bellHome =
      '<path d="M6 9a6 6 0 0 1 12 0c0 5 2 6 2 7H4c0-1 2-2 2-7"/>'
      '<path d="M10 20a2 2 0 0 0 4 0"/>';
  static const filter = '<path d="M4 7h16M7 12h10M10 17h4"/>';

  /// Search result: specialty / service.
  static const stethoscope =
      '<path d="M6 3v6a4 4 0 0 0 8 0V3"/>'
      '<path d="M10 13v3a4 4 0 0 0 8 0v-2"/><circle cx="18" cy="12" r="2"/>';

  /// Map "حدد موقعي".
  static const locate =
      '<circle cx="12" cy="12" r="6.5"/>'
      '<circle cx="12" cy="12" r="2.2"/>'
      '<path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3"/>';
  static const chevronDown = '<path d="m6 9 6 6 6-6"/>';
  static const chevronUp = '<path d="m6 15 6-6 6 6"/>';
  static const check = '<path d="m5 12.5 4.5 4.5L19 7.5"/>';

  /// Settings "تغيير كلمة المرور".
  static const lock =
      '<rect x="5" y="10.5" width="14" height="10" rx="2.5"/>'
      '<path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/>';

  /// "حذف الحساب" / I4.
  static const trash =
      '<path d="M4 7h16M9 7V4.5h6V7M6.5 7l1 13h9l1-13"/>'
      '<path d="M10 11v5M14 11v5"/>';

  /// Profile "تواصل معنا".
  static const support = '<path d="M4 19.5 5.3 15A8 8 0 1 1 8.9 18.4z"/>';
  static const chat = '<path d="M4 5h16v11H9l-5 4z"/>';
  // Clinic page (D1). Use the *Fill icons with `filled: true`.
  static const phoneFill =
      '<path d="M6.6 3h3l1.5 4-2 1.5a12 12 0 0 0 5.4 5.4l1.5-2 4 1.5v3a2 2 0 0 '
      '1-2 2A16 16 0 0 1 4.6 5a2 2 0 0 1 2-2z"/>';
  static const pinFill =
      '<path fill-rule="evenodd" d="M12 2a7 7 0 0 0-7 7c0 5 7 13 7 13s7-8 7-13a7 '
      '7 0 0 0-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/>';
  static const clockFill =
      '<path fill-rule="evenodd" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm1 '
      '5v4.6l3 1.8-1 1.7-4-2.4V7z"/>';
  static const siren =
      '<path d="M7 18v-5a5 5 0 0 1 10 0v5"/>'
      '<path d="M5 21h14v-3H5zM12 3v2M4.5 6.5 6 8M19.5 6.5 18 8"/>';
  static const pin =
      '<path d="M12 21s7-6.6 7-12a7 7 0 0 0-14 0c0 5.4 7 12 7 12z"/>'
      '<circle cx="12" cy="9" r="2.5"/>';
  static const instagram =
      '<rect x="3" y="3" width="18" height="18" rx="5"/>'
      '<circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.8"/>';
  static const image =
      '<rect x="3" y="4" width="18" height="16" rx="3"/>'
      '<circle cx="9" cy="10" r="2"/><path d="m21 16-5-5-9 9"/>';
  static const camera =
      '<path d="M4 7h3l2-3h6l2 3h3v13H4z"/><circle cx="12" cy="13" r="4"/>';
  static const wifiOff =
      '<path d="M12 20h.01M8.5 16.4a5 5 0 0 1 7 0M5 12.9a10 10 0 0 1 5.2-2.7'
      'M19 12.9a10 10 0 0 0-2-1.5M2 8.8a15 15 0 0 1 4.2-2.6M22 8.8A15 15 0 '
      '0 0 10.7 5.1M3 3l18 18"/>';
  static const alertCircle =
      '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.5h.01"/>';
  static const mail =
      '<rect x="3" y="5" width="18" height="14" rx="3"/><path d="m4 7 8 6 8-6"/>';
}
