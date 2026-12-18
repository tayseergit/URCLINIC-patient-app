import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/emergency_summary_cubit.dart';
import '../widgets/emergency_success_card.dart';
import '../widgets/emergency_summary_card.dart';

/// F2-Summary. No header back button; "رجوع" in the bar returns to F1.
class EmergencySummaryScreen extends StatelessWidget {
  const EmergencySummaryScreen({super.key, required this.draft});

  final EmergencyDraft draft;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          EmergencySummaryCubit(c.read<AppointmentRepository>(), draft),
      child: _SummaryView(draft: draft),
    );
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({required this.draft});

  final EmergencyDraft draft;

  void _onState(BuildContext context, EmergencySummaryState s) {
    switch (s.status) {
      case EmergencySummaryStatus.success:
        final receipt = s.receipt!;
        if (receipt.alreadyRequested) {
          showAppToast(context, context.l10n.emergencyAlreadyRequested);
        }
        context.go(AppRoutes.emergencySuccess, extra: (draft, receipt));
      case EmergencySummaryStatus.failure:
        showAppToast(
          context,
          s.unavailable
              ? context.l10n.errorsEmergencyUnavailable
              : s.failure!.message(context.l10n),
        );
      case EmergencySummaryStatus.idle:
      case EmergencySummaryStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmergencySummaryCubit, EmergencySummaryState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: _onState,
      builder: (context, s) => Scaffold(
        bottomNavigationBar: AppBottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s10,
            children: [
              AppButton(
                context.l10n.bookingConfirm,
                variant: AppButtonVariant.red,
                onPressed: context.read<EmergencySummaryCubit>().confirm,
                disabled: s.isSubmitting,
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
              EmergencySummaryCard(draft: draft),
            ],
          ),
        ),
      ),
    );
  }
}

/// F3-GoToClinic. "الموقع" opens the clinic in Google Maps and "اتصل
/// بالعيادة" opens the phone app (no action when the clinic has no link).
class EmergencySuccessScreen extends StatelessWidget {
  const EmergencySuccessScreen({
    super.key,
    required this.draft,
    required this.receipt,
  });

  final EmergencyDraft draft;
  final EmergencyReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final clinic = draft.clinic;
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
                    context.l10n.emergencyGoNowTo(clinic.label),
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
            EmergencySuccessCard(draft: draft, receipt: receipt),
            const SizedBox(height: AppSpacing.s16),
            Column(
              spacing: AppSpacing.s10,
              children: [
                AppButton(
                  context.l10n.emergencyLocation,
                  variant: AppButtonVariant.soft,
                  icon: AppIcons.pin,
                  onPressed: clinic.mapsUrl == null
                      ? null
                      : () => ExternalLauncher.maps(clinic.mapsUrl!),
                ),
                AppButton(
                  context.l10n.emergencyCallClinic,
                  variant: AppButtonVariant.ghost,
                  icon: AppIcons.phoneFill,
                  onPressed: clinic.phone == null
                      ? null
                      : () => ExternalLauncher.call(clinic.phone!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
