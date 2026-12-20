import 'package:flutter/material.dart';

import '../../../data/models/offer.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../../utils/ar_date.dart';
import '../../utils/arabic_digits.dart';
import '../../l10n/l10n.dart';

/// How the date line under an offer is written in the demo.
enum OfferDateStyle {
  /// "لين ١٠ ديسمبر" on its own line (B1 strip).
  until,

  /// "`clinic` · لين ١٠ ديسمبر" (B4 list).
  clinicAndUntil,

  /// "من ١ ديسمبر إلى ١٠ ديسمبر · للحجز من التطبيق" (D1), no clinic line.
  range,
}

/// Coupon-style offer card (`.up-coupon`): orange % stub + text.
class OfferCoupon extends StatelessWidget {
  const OfferCoupon({
    super.key,
    required this.offer,
    this.dateStyle = OfferDateStyle.until,
    this.width = 248,
    this.onTap,
  });

  final Offer offer;
  final OfferDateStyle dateStyle;

  /// Null = full width.
  final double? width;
  final VoidCallback? onTap;

  static const _stub = 68.0;

  List<String> _lines(BuildContext context) {
    final until = context.l10n.widgetUntil(
      ArDate.dayMonth(offer.endDate, lang: context.languageCode),
    );
    return switch (dateStyle) {
      OfferDateStyle.until => [offer.clinicLabel, until],
      OfferDateStyle.clinicAndUntil => ['${offer.clinicLabel} · $until'],
      OfferDateStyle.range => [
        context.l10n.widgetRange(
          ArDate.dayMonth(
            offer.startDate ?? offer.endDate,
            lang: context.languageCode,
          ),
          ArDate.dayMonth(offer.endDate, lang: context.languageCode),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    final card = Material(
      color: AppColors.card,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap ?? () {},
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _percentStub(
                  context,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s2,
                      children: [
                        Text(
                          offer.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                        ),
                        for (final line in _lines(context))
                          Text(
                            line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(fontSize: 11.5),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Notches cut into the card on the dashed line (`::before/::after`).
    final notched = Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        for (final top in [true, false])
          PositionedDirectional(
            start: _stub - 7,
            top: top ? -7 : null,
            bottom: top ? null : -7,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: AppColors.page,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
    return width == null ? notched : SizedBox(width: width, child: notched);
  }

  Widget _percentStub(BuildContext context, {required bool rtl}) {
    return Container(
      width: _stub,
      decoration: const BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadiusDirectional.horizontal(
          start: Radius.circular(AppRadius.md),
        ),
      ),
      child: CustomPaint(
        painter: _DashedEndLine(rtl: rtl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.widgetPercent(
                context.isArabic
                    ? offer.percentLabel.arDigits
                    : offer.percentLabel,
              ),
              style: AppText.title.copyWith(
                fontSize: 20,
                color: AppColors.orange,
                height: 1.15,
              ),
            ),
            Text(
              context.l10n.widgetDiscount,
              style: AppText.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.orange,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical dashed line on the stub's end edge
/// (left in RTL, right in LTR).
class _DashedEndLine extends CustomPainter {
  const _DashedEndLine({required this.rtl});

  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.orangeLine
      ..strokeWidth = 1.5;
    final x = rtl ? 0.75 : size.width - 0.75;
    for (double y = 0; y < size.height; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedEndLine old) => old.rtl != rtl;
}
