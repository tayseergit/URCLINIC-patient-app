import 'package:flutter/painting.dart';

/// Design tokens from `docs/demo/shared/patient-tokens.css`.
/// Never hard-code colours inside screens; use these.
abstract final class AppColors {
  static const blue = Color(0xFF0074AD);
  static const blueInk = Color(0xFF006CA1);
  static const blueDeep = Color(0xFF0B5E8E);
  static const blueSoft = Color(0xFFE3F1F9);
  static const sky = Color(0xFFDDEEF8);
  static const navy = Color(0xFF003C5A);
  static const ink = Color(0xFF14212B);
  static const inkSoft = Color(0xFF3A4651);
  static const muted = Color(0xFF4F5B66);
  static const page = Color(0xFFF7F5F1);
  static const card = Color(0xFFFFFFFF);
  static const divider = Color(0xFFEEEAE3);
  static const controlLine = Color(0xFF7A8590);
  static const graySoft = Color(0xFFEEF1F4);
  static const green = Color(0xFF1B6E3A);
  static const greenSoft = Color(0xFFE2F3E7);
  static const red = Color(0xFFC92A2A);
  static const redInk = Color(0xFFA32020);
  static const redSoft = Color(0xFFFDECEC);
  static const redLine = Color(0xFFF1B9B9);
  static const orange = Color(0xFFC2410C);
  static const orangeSoft = Color(0xFFFFF1E6);
  static const orangeLine = Color(0xFFF3C9A8);
  static const amber = Color(0xFF9A5B00);
  static const amberSoft = Color(0xFFFFF2DC);
  static const dependant = Color(0xFF5B3E96);
  static const dependantSoft = Color(0xFFF0EDF8);
  static const insSoft = Color(0xFFE6F1F8);
  static const booked = Color(0xFF5C6670);
  static const onBooked = Color(0xFFE2E7EB);
  static const leave = Color(0xFFE9ECEF);
  static const placeholder = Color(0xFF9CC6E2);
  static const grab = Color(0xFFD3DAE0);
  static const onColor = Color(0xFFFFFFFF);

  /// C3 map land (`.up-map` background).
  static const mapLand = Color(0xFFEEF0EA);
  static const overlay = Color(0x730A141E); // rgba(10,20,30,.45)
  static const focusRing = Color(0xFF003C5A);
}
