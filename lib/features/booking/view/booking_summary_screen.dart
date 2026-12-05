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
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';

/// "المريض" value: name, plus relation tag for a dependant.
Widget _patientValue(BookingDraft d) {
  final dep = d.dependant;
  final name = Text(
    dep?.displayName ?? d.patientName,
    style: AppText.body.copyWith(fontWeight: FontWeight.w600),
  );
  if (dep == null) return name;
  return Wrap(
    spacing: AppSpacing.s6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [name, AppTag(dep.relation, tone: AppTagTone.dependant)],
  );
}

/// E4-Summary / E4-Summary-Dependant
class BookingSummaryScreen extends StatelessWidget {
  const BookingSummaryScreen({super.key, required this.draft});

  final BookingDraft draft;

  Future<void> _confirm(BuildContext context) async {
    final appt = await context.read<AppointmentRepository>().book();
    if (context.mounted) {
      context.go(AppRoutes.bookingSuccess, extra: (draft, appt.number));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AppBottomBar(
        child: AppButton(
          BookingStrings.confirm,
          onPressed: () => _confirm(context),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            const AppHeader(title: BookingStrings.summaryTitle),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              child: AppKeyValue([
                (BookingStrings.date, ArDate.fullDate(draft.dateTime)),
                (BookingStrings.time, ArDate.time(draft.dateTime)),
                (BookingStrings.department, draft.department),
                (BookingStrings.doctor, draft.doctor.name),
                (BookingStrings.clinic, draft.clinic.label),
                (BookingStrings.area, draft.clinic.area ?? ''),
                (BookingStrings.patient, _patientValue(draft)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// E5-Success
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({
    super.key,
    required this.draft,
    required this.number,
  });

  final BookingDraft draft;
  final int number;

  @override
  Widget build(BuildContext context) {
    final name = draft.dependant?.displayName ?? draft.patientName;
    return Scaffold(
      bottomNavigationBar: AppBottomBar(
        child: AppButton(
          BookingStrings.goToAppointments,
          variant: AppButtonVariant.navy,
          onPressed: () => context.go(AppRoutes.appointments),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s24 * 2,
            AppSpacing.s16,
            AppSpacing.s24,
          ),
          children: [
            Column(
              spacing: AppSpacing.s10,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.greenSoft,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const AppIcon(
                    AppIcons.check,
                    size: 34,
                    strokeWidth: 2.4,
                    color: AppColors.green,
                  ),
                ),
                Text(
                  BookingStrings.success,
                  style: AppText.title,
                  textAlign: TextAlign.center,
                ),
                Text(
                  BookingStrings.confirmedFor(name),
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    fontSize: 15,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              child: AppKeyValue([
                (BookingStrings.patient, _patientValue(draft)),
                (BookingStrings.clinic, draft.clinic.label),
                (BookingStrings.doctor, draft.doctor.name),
                (BookingStrings.specialty, draft.department),
                (BookingStrings.date, ArDate.fullDate(draft.dateTime)),
                (BookingStrings.time, ArDate.time(draft.dateTime)),
                (BookingStrings.address, draft.clinic.address ?? ''),
                (BookingStrings.number, '#${number.arDigits}'),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
