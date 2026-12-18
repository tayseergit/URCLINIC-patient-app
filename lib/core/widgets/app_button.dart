import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// `.up-btn` variants.
enum AppButtonVariant { primary, navy, soft, ghost, red, redOutline, white }

/// Pill button from the demo.
///
/// [onPressed] null means "no action in the demo": the button still looks
/// enabled. Use [disabled] for the real disabled style.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.small = false,
    this.expand = true,
    this.disabled = false,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// `.up-btn.sm` (40px, 14px text).
  final bool small;

  /// Full width (`.up-btn.full`).
  final bool expand;
  final bool disabled;

  /// Shows a spinner instead of the label and ignores taps. Keeps the
  /// variant colours (unlike [disabled]).
  final bool loading;
  final String? icon;

  (Color bg, Color fg, Color? border) get _colors => switch (variant) {
    AppButtonVariant.primary => (AppColors.blue, AppColors.onColor, null),
    AppButtonVariant.navy => (AppColors.navy, AppColors.onColor, null),
    AppButtonVariant.soft => (AppColors.blueSoft, AppColors.blueInk, null),
    AppButtonVariant.ghost => (
      AppColors.card,
      AppColors.navy,
      AppColors.controlLine,
    ),
    AppButtonVariant.red => (AppColors.red, AppColors.onColor, null),
    AppButtonVariant.redOutline => (
      AppColors.card,
      AppColors.red,
      AppColors.redLine,
    ),
    AppButtonVariant.white => (AppColors.card, AppColors.red, null),
  };

  @override
  Widget build(BuildContext context) {
    var (bg, fg, border) = _colors;
    if (disabled) {
      (bg, fg, border) = (AppColors.graySoft, AppColors.muted, null);
    }
    final height = small ? AppSizes.controlHSm : AppSizes.controlH;
    final style = AppText.button.copyWith(color: fg, fontSize: small ? 14 : 15);

    final child = loading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.s8,
            children: [
              if (icon != null) AppIcon(icon!, color: fg, size: 20),
              Flexible(
                child: Text(
                  label,
                  style: style,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final button = Material(
      color: bg,
      shape: StadiumBorder(
        side: border == null
            ? BorderSide.none
            : BorderSide(color: border, width: 1.5),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: (disabled || loading) ? null : (onPressed ?? () {}),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(
            horizontal: small ? AppSpacing.s16 : AppSpacing.s24,
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Underlined-free text link (`.up-link`).
class AppLink extends StatelessWidget {
  const AppLink(this.label, {super.key, this.onTap, this.fontSize = 13});

  final String label;
  final VoidCallback? onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: AppText.bodyStrong.copyWith(
              color: AppColors.blueInk,
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed "add" button (`.up-add`), e.g. "إضافة مريض جديد".
class AppAddButton extends StatelessWidget {
  const AppAddButton(this.label, {super.key, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed ?? () {},
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: CustomPaint(
        painter: const _DashedBorderPainter(),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.controlH),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s6,
            children: [
              const AppIcon(AppIcons.plus, color: AppColors.blueInk, size: 20),
              Text(
                label,
                style: AppText.bodyStrong.copyWith(color: AppColors.blueInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppRadius.md),
    ).deflate(0.75);
    final paint = Paint()
      ..color = AppColors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (double d = 0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
