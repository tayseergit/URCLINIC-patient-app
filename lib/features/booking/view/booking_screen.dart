import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/models/doctor.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/booking_cubit.dart';

/// E3 booking form: E3-Day, E3-Time, E3-Dependants (+ X2 report picker,
/// X3 camera permission / denied).
class BookingScreen extends StatelessWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.department,
  });

  final String doctorId;
  final String department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => BookingCubit(
        c.read<ClinicRepository>(),
        c.read<ProfileRepository>(),
        doctorId: doctorId,
      ),
      child: _BookingView(department: department),
    );
  }
}

class _BookingView extends StatelessWidget {
  const _BookingView({required this.department});

  final String department;

  Future<void> _addReport(BuildContext context) async {
    final cubit = context.read<BookingCubit>();
    final source =
        await showPickSourceSheet(context, title: PickerStrings.addReport);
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
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, s) => Scaffold(
        bottomNavigationBar: AppBottomBar(
          child: AppButton(
            BookingStrings.next,
            disabled: !s.canContinue,
            onPressed: () => context.push(
              AppRoutes.bookingSummary,
              extra: cubit.draft(department: department),
            ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: s.selectedDay == null
              ? const SizedBox.shrink()
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  children: [
                    const AppHeader(title: BookingStrings.formTitle),
                    const SizedBox(height: AppSpacing.s24),
                    Text(
                      ArDate.weekdayDayMonth(s.selectedDay!),
                      style: AppText.h2,
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    _DayStrip(
                      days: s.days,
                      selected: s.selectedDay!,
                      onSelect: cubit.selectDay,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppSegmented<SlotPeriod>(
                        full: false,
                        selected: s.period,
                        onChanged: cubit.setPeriod,
                        options: const [
                          (SlotPeriod.morning, BookingStrings.morning),
                          (SlotPeriod.evening, BookingStrings.evening),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _SlotGrid(
                      slots: s.periodSlots,
                      selected: s.selectedSlot,
                      onSelect: cubit.selectSlot,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    Text(BookingStrings.bookingFor, style: AppText.h2),
                    const SizedBox(height: AppSpacing.s10),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppSegmented<bool>(
                        full: false,
                        selected: s.forDependant,
                        onChanged: cubit.setForDependant,
                        options: const [
                          (false, BookingStrings.me),
                          (true, BookingStrings.dependant),
                        ],
                      ),
                    ),
                    if (s.forDependant) ...[
                      const SizedBox(height: AppSpacing.s10),
                      _DependantPicker(
                        dependants: s.dependants,
                        selected: s.selectedDependant,
                        onSelect: cubit.selectDependant,
                        onAdd: () => context.push(
                          '${AppRoutes.addPatient}?from=booking',
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s24),
                    _HistoryField(
                      value: s.history,
                      onChanged: cubit.setHistory,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    Text(BookingStrings.reportOptional, style: AppText.h2),
                    const SizedBox(height: AppSpacing.s10),
                    if (s.reportFile != null)
                      AppFileChip(
                        name: s.reportFile!,
                        onRemove: cubit.removeReport,
                      )
                    else
                      AppAddButton(
                        PickerStrings.addReport,
                        onPressed: () => _addReport(context),
                      ),
                    if (s.permissionDenied) ...[
                      const SizedBox(height: AppSpacing.s10),
                      const AppAlert(
                        icon: AppIcons.info,
                        showIcon: false,
                        text: PickerStrings.denied,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s16),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Days strip (`.up-days` / `.up-day`): 58x78 tiles, selected = navy.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.days,
    required this.selected,
    required this.onSelect,
  });

  final List<DateTime> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          for (final d in days)
            _day(d, d == selected),
        ],
      ),
    );
  }

  Widget _day(DateTime d, bool on) {
    final r = BorderRadius.circular(AppRadius.md);
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? AppColors.navy : AppColors.card,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: () => onSelect(d),
          child: SizedBox(
            width: 58,
            height: 78,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s2,
              children: [
                Text(
                  ArDate.weekday(d),
                  style: AppText.caption.copyWith(
                    fontSize: 11.5,
                    height: 1.3,
                    color: on ? AppColors.sky : AppColors.muted,
                  ),
                ),
                Text(
                  d.day.arDigits,
                  style: AppText.title.copyWith(
                    fontSize: 20,
                    height: 1.2,
                    color: on ? AppColors.onColor : AppColors.navy,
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

/// Time slots (`.up-slots`): 3 columns, 48px; booked = grey "محجوز".
class _SlotGrid extends StatelessWidget {
  const _SlotGrid({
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
          children: [for (final s in slots) SizedBox(width: w, child: _slot(s))],
        );
      },
    );
  }

  Widget _slot(TimeSlot s) {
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
                  ArDate.clock(s.time),
                  style: AppText.body.copyWith(
                    fontSize: s.booked ? 12.5 : 14,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: fg,
                  ),
                ),
                if (s.booked)
                  Text(
                    BookingStrings.booked,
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

/// Dependant radio list (`.up-who` / `.up-opt`) + "إضافة مريض جديد".
class _DependantPicker extends StatelessWidget {
  const _DependantPicker({
    required this.dependants,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  final List<Dependant> dependants;
  final Dependant? selected;
  final ValueChanged<Dependant> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        for (final d in dependants)
          _option(d, d == selected),
        AppAddButton(BookingStrings.addPatient, onPressed: onAdd),
      ],
    );
  }

  Widget _option(Dependant d, bool on) {
    final r = BorderRadius.circular(AppRadius.md);
    return Semantics(
      selected: on,
      child: Material(
        color: on ? AppColors.blueSoft : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(
            color: on ? AppColors.blue : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: () => onSelect(d),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.controlH),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                AppRadio(selected: on),
                Expanded(
                  child: Text(
                    d.displayName,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                AppTag(d.relation, tone: AppTagTone.dependant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "أضف التاريخ الطبي" textarea with "٠/٢٥٠" counter.
class _HistoryField extends StatefulWidget {
  const _HistoryField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_HistoryField> createState() => _HistoryFieldState();
}

class _HistoryFieldState extends State<_HistoryField> {
  late final _controller = TextEditingController(text: widget.value);

  static const _max = 250;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Text(BookingStrings.addHistory, style: AppText.h2),
        // `.up-f textarea` is 104px tall: 3 lines + padding.
        AppTextField(
          controller: _controller,
          hint: BookingStrings.addHistory,
          maxLines: 3,
          maxLength: _max,
          onChanged: widget.onChanged,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            BookingStrings.counter(widget.value.length, _max),
            style: AppText.caption,
          ),
        ),
      ],
    );
  }
}
