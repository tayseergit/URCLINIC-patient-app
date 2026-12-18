import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../data/models/doctor.dart';

/// Time slots (`.up-slots`): 3 columns, 48px; booked = grey "محجوز".
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.selected,
    required this.onSelect,
  });

  final List<TimeSlot> slots;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.s8 * 2) / 3;
        return Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final s in slots) SizedBox(width: w, child: _slot(context, s)),
          ],
        );
      },
    );
  }

  Widget _slot(BuildContext context, TimeSlot s) {
    final on = s == selected;
    final bg = s.booked
        ? AppColors.booked
        : on
        ? AppColors.blue
        : AppColors.card;
    final fg = s.booked
        ? AppColors.onBooked
        : on
        ? AppColors.onColor
        : AppColors.navy;
    final r = BorderRadius.circular(AppRadius.sm);
    return Semantics(
      selected: on,
      enabled: !s.booked,
      button: true,
      child: Material(
        color: bg,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: s.booked ? null : () => onSelect(s),
          child: SizedBox(
            height: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ArDate.clock(s.time, lang: context.languageCode),
                  style: AppText.body.copyWith(
                    fontSize: s.booked ? 12.5 : 14,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: fg,
                  ),
                ),
                if (s.booked)
                  Text(
                    context.l10n.bookingBooked,
                    style: AppText.caption.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: AppColors.onColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
