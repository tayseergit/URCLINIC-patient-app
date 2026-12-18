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
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../core/l10n/l10n.dart';

String _patientName(EmergencyDraft d) =>
    d.dependant?.displayName ?? d.patientName;

AppTag _emergencyTag(BuildContext context) =>
    AppTag(context.l10n.commonEmergency, tone: AppTagTone.emergency);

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
              context.l10n.bookingConfirm,
              variant: AppButtonVariant.red,
              onPressed: () => _confirm(context),
            ),
            AppButton(
              context.l10n.commonBack,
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
            AppHeader(
              title: context.l10n.emergencySummaryTitle,
              showBack: false,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              child: AppKeyValue([
                (context.l10n.emergencyType, _emergencyTag(context)),
                (context.l10n.commonTime, context.l10n.emergencyNow),
                (context.l10n.commonClinic, draft.clinic.label),
                (context.l10n.bookingArea, draft.clinic.area ?? ''),
                (context.l10n.commonPatient, _patientName(draft)),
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
          context.l10n.bookingGoToAppointments,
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
              title: context.l10n.emergencyTitle,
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
                    context.l10n.emergencySuccess,
                    style: AppText.title,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    context.l10n.emergencyGoNowTo(draft.clinic.label),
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
                (
                  context.l10n.emergencyNumber,
                  '#${context.digits(appointment.number)}',
                ),
                (context.l10n.emergencyType, _emergencyTag(context)),
                (
                  context.l10n.emergencyBookedAt,
                  ArDate.fullDateTime(
                    appointment.dateTime,
                    lang: context.languageCode,
                  ),
                ),
                (context.l10n.commonPatient, _patientName(draft)),
                (context.l10n.emergencyClinicName, draft.clinic.label),
                (
                  context.l10n.emergencyStatus,
                  AppTag(
                    context.l10n.commonGoToClinic,
                    tone: AppTagTone.emergency,
                  ),
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.s16),
            Column(
              spacing: AppSpacing.s10,
              children: [
                AppButton(
                  context.l10n.emergencyLocation,
                  variant: AppButtonVariant.soft,
                  icon: AppIcons.pin,
                ),
                AppButton(
                  context.l10n.emergencyCallClinic,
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
