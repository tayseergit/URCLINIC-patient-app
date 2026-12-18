import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../cubit/booking_calendar.dart';
import '../cubit/booking_cubit.dart';
import 'slot_grid.dart';
import 'slots_skeleton.dart';

/// Everything under the day strip: the period switch and times, or the note
/// for a leave day / a day or period with no times, or the load states.
class BookingSlots extends StatelessWidget {
  const BookingSlots({super.key, required this.state});

  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    final day = state.selectedDay;
    final l10n = context.l10n;

    switch (state.slotsStatus) {
      case SlotsStatus.loading:
        return const SlotsSkeleton();
      case SlotsStatus.failure:
        return AppErrorView(
          offline: state.slotsOffline,
          onRetry: cubit.retrySlots,
        );
      case SlotsStatus.idle:
        if (day == null) return AppNote(l10n.bookingNoTimesDay);
        return AppNote(
          day.status == BookingDayStatus.leave
              ? l10n.bookingDoctorOnLeave(
                  ArDate.fullDate(day.leaveEnd!, lang: context.languageCode),
                )
              : l10n.bookingNoTimesDay,
        );
      case SlotsStatus.ready:
        if (state.slots.isEmpty) return AppNote(l10n.bookingNoTimesDay);
        final slots = state.periodSlots;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppSegmented<SlotPeriod>(
                full: false,
                selected: state.period,
                onChanged: cubit.setPeriod,
                options: [
                  (SlotPeriod.morning, l10n.bookingMorning),
                  (SlotPeriod.evening, l10n.bookingEvening),
                ],
              ),
            ),
            if (slots.isEmpty)
              AppNote(l10n.bookingNoTimesPeriod)
            else
              SlotGrid(
                slots: slots,
                selected: state.selectedSlot,
                onSelect: cubit.selectSlot,
              ),
          ],
        );
    }
  }
}
