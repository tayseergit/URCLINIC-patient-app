import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../core/l10n/l10n.dart';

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
    children: [
      name,
      AppTag(dep.relation, tone: AppTagTone.dependant),
    ],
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
          context.l10n.bookingConfirm,
          onPressed: () => _confirm(context),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            AppHeader(title: context.l10n.bookingSummaryTitle),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              child: AppKeyValue([
                (
                  context.l10n.bookingDate,
                  ArDate.fullDate(draft.dateTime, lang: context.languageCode),
                ),
                (
                  context.l10n.commonTime,
                  ArDate.time(draft.dateTime, lang: context.languageCode),
                ),
                (context.l10n.bookingDepartment, draft.department),
                (context.l10n.commonDoctor, draft.doctor.name),
                (context.l10n.commonClinic, draft.clinic.label),
                (context.l10n.bookingArea, draft.clinic.area ?? ''),
                (context.l10n.commonPatient, _patientValue(draft)),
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
          context.l10n.bookingGoToAppointments,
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
                const AppSuccessMark(),
                Text(
                  context.l10n.bookingSuccess,
                  style: AppText.title,
                  textAlign: TextAlign.center,
                ),
                Text(
                  context.l10n.bookingConfirmedFor(name),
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
                (context.l10n.commonPatient, _patientValue(draft)),
                (context.l10n.commonClinic, draft.clinic.label),
                (context.l10n.commonDoctor, draft.doctor.name),
                (context.l10n.commonSpecialty, draft.department),
                (
                  context.l10n.bookingDate,
                  ArDate.fullDate(draft.dateTime, lang: context.languageCode),
                ),
                (
                  context.l10n.commonTime,
                  ArDate.time(draft.dateTime, lang: context.languageCode),
                ),
                (context.l10n.commonAddress, draft.clinic.address ?? ''),
                (
                  context.l10n.commonAppointmentNo,
                  '#${context.digits(number)}',
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
