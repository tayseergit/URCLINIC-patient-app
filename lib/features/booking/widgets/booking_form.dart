import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_pickers.dart';
import '../cubit/booking_cubit.dart';
import 'booking_day_strip.dart';
import 'booking_slots.dart';
import 'dependant_picker.dart';
import 'history_field.dart';

/// E3 body: day strip, times, who the booking is for, history and report.
class BookingForm extends StatelessWidget {
  const BookingForm({super.key, required this.state});

  final BookingState state;

  Future<void> _addReport(BuildContext context) async {
    final cubit = context.read<BookingCubit>();
    final source = await showPickSourceSheet(
      context,
      title: context.l10n.pickerAddReport,
    );
    if (source == null || !context.mounted) return;
    if (source == PickSource.camera) {
      final allowed = await showOsPermissionDialog(context);
      allowed ? cubit.attachReport() : cubit.denyPermission();
    } else {
      cubit.attachReport();
    }
  }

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
        Text(context.l10n.bookingReportOptional, style: AppText.h2),
        const SizedBox(height: AppSpacing.s10),
        if (s.reportFile != null)
          AppFileChip(name: s.reportFile!, onRemove: cubit.removeReport)
        else
          AppAddButton(
            context.l10n.pickerAddReport,
            onPressed: () => _addReport(context),
          ),
        if (s.permissionDenied) ...[
          const SizedBox(height: AppSpacing.s10),
          AppAlert(
            icon: AppIcons.info,
            showIcon: false,
            text: context.l10n.pickerDenied,
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
      ],
    );
  }
}
