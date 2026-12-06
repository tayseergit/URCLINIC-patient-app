import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/cards/appointment_card.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/appointments_cubit.dart';

/// G1 "مواعيدي" (tab root). "تواصل معنا" and tapping a card have no action
/// in the demo; "إلغاء" opens G2.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key, this.tab = AppointmentsTab.upcoming});

  final AppointmentsTab tab;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          AppointmentsCubit(c.read<AppointmentRepository>(), tab: tab),
      child: const _AppointmentsView(),
    );
  }
}

class _AppointmentsView extends StatelessWidget {
  const _AppointmentsView();

  /// G2-CancelConfirm → G1-CancelToast.
  Future<void> _confirmCancel(BuildContext context, Appointment a) async {
    final cubit = context.read<AppointmentsCubit>();
    final ok = await showAppDialog<bool>(
      context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          Text(
            AppointmentsStrings.confirmCancel,
            textAlign: TextAlign.center,
            style: AppText.h2,
          ),
          Text(
            AppointmentsStrings.apptNumber(a.number),
            textAlign: TextAlign.center,
            style: AppText.bodySoft,
          ),
          AppButton(
            AppointmentsStrings.cancelAppointment,
            variant: AppButtonVariant.red,
            onPressed: () => Navigator.pop(ctx, true),
          ),
          AppButton(
            AppointmentsStrings.back,
            variant: AppButtonVariant.ghost,
            onPressed: () => Navigator.pop(ctx, false),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await cubit.cancel(a.number);
    if (context.mounted) {
      showAppToast(context, AppointmentsStrings.cancelledToast);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<AppointmentsCubit, AppointmentsState>(
          builder: (context, s) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
              120,
            ),
            children: [
              const AppHeader(
                title: AppointmentsStrings.title,
                showBack: false,
              ),
              const SizedBox(height: AppSpacing.s12),
              AppSegmented<AppointmentsTab>(
                selected: s.tab,
                // The tab lives in the URL (keyed route), so every link to
                // G1 opens on its own tab ("القادمة" unless ?tab=…).
                onChanged: (t) => context.go(
                  t == AppointmentsTab.upcoming
                      ? AppRoutes.appointments
                      : '${AppRoutes.appointments}?tab=${t.name}',
                ),
                options: const [
                  (AppointmentsTab.upcoming, AppointmentsStrings.upcoming),
                  (AppointmentsTab.completed, AppointmentsStrings.completed),
                  (AppointmentsTab.cancelled, AppointmentsStrings.cancelled),
                ],
              ),
              for (final a in s.items) ...[
                const SizedBox(height: AppSpacing.s12),
                AppointmentCard(
                  appointment: a,
                  onCancel: a.status == AppointmentStatus.confirmed
                      ? () => _confirmCancel(context, a)
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
