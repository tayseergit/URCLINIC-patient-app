import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Type scale used by the demo (`.up-title`, `.up-h2`, ...). Font: Cairo.
abstract final class AppText {
  /// Bundled in assets/fonts (see pubspec.yaml).
  static const fontFamily = 'Cairo';

  static TextStyle _cairo(double size, FontWeight weight, Color color,
          [double height = 1.5]) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  /// `.up-title` 22/700 navy
  static final title = _cairo(22, FontWeight.w700, AppColors.navy, 1.35);

  /// `.up-hd .up-h2` 20/600 navy (screen header)
  static final header = _cairo(20, FontWeight.w600, AppColors.navy, 1.4);

  /// `.up-h2` 17/600 navy
  static final h2 = _cairo(17, FontWeight.w600, AppColors.navy, 1.4);

  static final bodyStrong = _cairo(15, FontWeight.w600, AppColors.ink);
  static final body = _cairo(14, FontWeight.w400, AppColors.ink);
  static final bodySoft = _cairo(13, FontWeight.w400, AppColors.inkSoft, 1.7);
  static final label = _cairo(13.5, FontWeight.w500, AppColors.inkSoft);
  static final caption = _cairo(12.5, FontWeight.w400, AppColors.muted);
  static final button = _cairo(15, FontWeight.w600, AppColors.onColor);
  static final tab = _cairo(11.5, FontWeight.w500, AppColors.muted);
}
