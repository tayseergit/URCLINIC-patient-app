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
import '../../../data/models/appointment.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';

String _patientName(EmergencyDraft d) =>
    d.dependant?.displayName ?? d.patientName;

const _emergencyTag = AppTag(
  ClinicStrings.emergency,
  tone: AppTagTone.emergency,
);

/// F2-Summary. No header back button; "رجوع" in the bar returns to F1.
class EmergencySummaryScreen extends StatelessWidget {
  const EmergencySummaryScreen({super.key, required this.draft});

  final EmergencyDraft draft;

  Future<void> _confirm(BuildContext context) async {
    final appt = await context.read<AppointmentRepository>().bookEmergency();
    if (context.mounted) {
      context.go(AppRoutes.emergencySuccess, extra: (draft, appt));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AppBottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s10,
          children: [
            AppButton(
              BookingStrings.confirm,
              variant: AppButtonVariant.red,
              onPressed: () => _confirm(context),
            ),
            AppButton(
              EmergencyStrings.back,
              variant: AppButtonVariant.ghost,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            const AppHeader(
              title: EmergencyStrings.summaryTitle,
              showBack: false,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              child: AppKeyValue([
                (EmergencyStrings.type, _emergencyTag),
                (EmergencyStrings.time, EmergencyStrings.now),
                (BookingStrings.clinic, draft.clinic.label),
                (BookingStrings.area, draft.clinic.area ?? ''),
                (BookingStrings.patient, _patientName(draft)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// F3-GoToClinic. "الموقع" / "اتصل بالعيادة" have no action in the demo.
class EmergencySuccessScreen extends StatelessWidget {
  const EmergencySuccessScreen({
    super.key,
    required this.draft,
    required this.appointment,
  });

  final EmergencyDraft draft;
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            AppHeader(
              title: EmergencyStrings.title,
              onBack: () => context.go(AppRoutes.home),
            ),
            const SizedBox(height: AppSpacing.s16),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Column(
                spacing: AppSpacing.s8,
                children: [
                  const AppSuccessMark(),
                  Text(
                    EmergencyStrings.success,
                    style: AppText.title,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    EmergencyStrings.goNowTo(draft.clinic.label),
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(
                      fontSize: 15,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              child: AppKeyValue([
                (EmergencyStrings.number, '#${appointment.number.arDigits}'),
                (EmergencyStrings.type, _emergencyTag),
                (
                  EmergencyStrings.bookedAt,
                  ArDate.fullDateTime(appointment.dateTime),
                ),
                (BookingStrings.patient, _patientName(draft)),
                (EmergencyStrings.clinicName, draft.clinic.label),
                (
                  EmergencyStrings.status,
                  const AppTag(
                    EmergencyStrings.goToClinic,
                    tone: AppTagTone.emergency,
                  ),
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.s16),
            const Column(
              spacing: AppSpacing.s10,
              children: [
                AppButton(
                  EmergencyStrings.location,
                  variant: AppButtonVariant.soft,
                  icon: AppIcons.pin,
                ),
                AppButton(
                  EmergencyStrings.callClinic,
                  variant: AppButtonVariant.ghost,
                  icon: AppIcons.phoneFill,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
