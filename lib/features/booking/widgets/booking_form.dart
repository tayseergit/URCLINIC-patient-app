import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../cubit/booking_cubit.dart';
import '../../reports/widgets/reports_section.dart';
import 'booking_day_strip.dart';
import 'booking_slots.dart';
import 'dependant_picker.dart';
import 'history_field.dart';

/// E3 body: day strip, times, who the booking is for, history and report.
class BookingForm extends StatelessWidget {
  const BookingForm({super.key, required this.state});

  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    final s = state;
    final day = s.selectedDay;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        AppHeader(title: context.l10n.bookingFormTitle),
        const SizedBox(height: AppSpacing.s24),
        if (day != null) ...[
          Text(
            ArDate.weekdayDayMonth(day.date, lang: context.languageCode),
            style: AppText.h2,
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        BookingDayStrip(days: s.days, selected: day, onSelect: cubit.selectDay),
        const SizedBox(height: AppSpacing.s24),
        BookingSlots(state: s),
        const SizedBox(height: AppSpacing.s24),
        Text(context.l10n.bookingBookingFor, style: AppText.h2),
        const SizedBox(height: AppSpacing.s10),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppSegmented<bool>(
            full: false,
            selected: s.forDependant,
            onChanged: cubit.setForDependant,
            options: [
              (false, context.l10n.bookingMe),
              (true, context.l10n.bookingDependant),
            ],
          ),
        ),
        if (s.forDependant) ...[
          const SizedBox(height: AppSpacing.s10),
          DependantPicker(
            dependants: s.dependants,
            selected: s.selectedDependant,
            onSelect: cubit.selectDependant,
            onAdd: () async {
              final saved = await context.push<bool>(
                '${AppRoutes.addPatient}?from=booking',
              );
              if (saved == true) cubit.reloadDependants();
            },
          ),
        ],
        const SizedBox(height: AppSpacing.s24),
        HistoryField(value: s.history, onChanged: cubit.setHistory),
        const SizedBox(height: AppSpacing.s24),
        // A report belongs to the patient, so it follows who the booking is for.
        if (!s.forDependant || s.selectedDependant != null)
          ReportsSection(
            dependantId: s.forDependant ? s.selectedDependant!.id : null,
            title: context.l10n.bookingReportOptional,
            addLabel: context.l10n.pickerAddReport,
          ),
        const SizedBox(height: AppSpacing.s16),
      ],
    );
  }
}
