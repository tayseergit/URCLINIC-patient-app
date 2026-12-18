import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../cubit/booking_calendar.dart';

/// Days strip (`.up-days` / `.up-day`): 58x78 tiles, selected = navy, leave
/// = grey with "إجازة". It starts on a Friday and scrolls through the whole
/// booking window.
class BookingDayStrip extends StatefulWidget {
  const BookingDayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
  });

  final List<BookingDay> days;
  final BookingDay? selected;
  final ValueChanged<DateTime> onSelect;

  @override
  State<BookingDayStrip> createState() => _BookingDayStripState();
}

class _BookingDayStripState extends State<BookingDayStrip> {
  static const _tile = 58.0;
  static const _extent = _tile + AppSpacing.s8;

  final _controller = ScrollController();

  @override
  void didUpdateWidget(BookingDayStrip old) {
    super.didUpdateWidget(old);
    // The form opens on its first bookable day: bring it into view.
    if (old.selected == null && widget.selected != null) _reveal();
  }

  void _reveal() {
    final index = widget.days.indexWhere(
      (d) => d.date == widget.selected!.date,
    );
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) return;
      _controller.jumpTo(
        (index * _extent).clamp(0, _controller.position.maxScrollExtent),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        itemCount: widget.days.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
        itemBuilder: (context, i) {
          final d = widget.days[i];
          return _DayTile(
            day: d,
            selected: d.date == widget.selected?.date,
            onTap: d.isSelectable ? () => widget.onSelect(d.date) : null,
          );
        },
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final BookingDay day;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final leave = day.status == BookingDayStatus.leave;
    final grey = day.status != BookingDayStatus.open;
    final r = BorderRadius.circular(AppRadius.md);
    final bg = grey
        ? AppColors.leave
        : selected
        ? AppColors.navy
        : AppColors.card;
    final dim = grey ? AppColors.booked : null;
    return Semantics(
      selected: selected,
      enabled: onTap != null,
      button: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: r,
          // A selected leave day keeps its grey with a navy ring.
          border: grey && selected
              ? Border.all(color: AppColors.navy, width: 2)
              : null,
        ),
        child: Material(
          color: bg,
          borderRadius: r,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: SizedBox(
              width: 58,
              height: 78,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.s2,
                children: [
                  Text(
                    ArDate.weekday(day.date, lang: context.languageCode),
                    style: AppText.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.3,
                      color:
                          dim ?? (selected ? AppColors.sky : AppColors.muted),
                    ),
                  ),
                  Text(
                    context.digits(day.date.day),
                    style: AppText.title.copyWith(
                      fontSize: 20,
                      height: 1.2,
                      color:
                          dim ??
                          (selected ? AppColors.onColor : AppColors.navy),
                    ),
                  ),
                  if (leave)
                    Text(
                      context.l10n.bookingLeaveLabel,
                      style: AppText.caption.copyWith(
                        fontSize: 11.5,
                        height: 1.3,
                        color: AppColors.booked,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
