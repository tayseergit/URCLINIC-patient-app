import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/cards/appointment_card.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/appointments_cubit.dart';
import '../widgets/appointments_empty.dart';
import '../widgets/appointments_skeleton.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';

/// G1 "مواعيدي" (tab root). "تواصل معنا" and tapping a card have no action
/// in the demo; "إلغاء" opens G2.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key, this.tab = AppointmentsTab.upcoming});

  final AppointmentsTab tab;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(tab),
      create: (c) =>
          AppointmentsCubit(c.read<AppointmentRepository>(), tab: tab),
      child: BlocListener<AppLocaleCubit, Locale>(
        listenWhen: (a, b) => a.languageCode != b.languageCode,
        listener: (context, locale) =>
            context.read<AppointmentsCubit>().relocalize(locale.languageCode),
        child: const _AppointmentsView(),
      ),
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
      builder: (ctx) => _CancelDialogBody(
        number: a.number,
        // Runs while the dialog stays open with its button loading.
        onConfirm: () => cubit.cancel(a.number),
      ),
    );
    if (!context.mounted) return;
    if (ok == false) {
      showAppToast(context, context.l10n.errorsUnknown);
      return;
    }
    if (ok == true) {
      showAppToast(context, context.l10n.appointmentsCancelledToast);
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
              AppHeader(
                title: context.l10n.commonMyAppointments,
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
                options: [
                  (AppointmentsTab.upcoming, context.l10n.appointmentsUpcoming),
                  (
                    AppointmentsTab.completed,
                    context.l10n.appointmentsCompleted,
                  ),
                  (
                    AppointmentsTab.cancelled,
                    context.l10n.appointmentsCancelled,
                  ),
                ],
              ),
              if (s.status == AppointmentsStatus.loading)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s12),
                  child: AppointmentsSkeleton(),
                ),
              if (s.status == AppointmentsStatus.ready && s.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s12),
                  child: AppointmentsEmpty(),
                ),
              if (s.status == AppointmentsStatus.failure)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s24),
                  child: AppErrorView(
                    offline: s.offline,
                    onRetry: () =>
                        context.read<AppointmentsCubit>().selectTab(s.tab),
                  ),
                ),
              for (final a in s.items) ...[
                const SizedBox(height: AppSpacing.s12),
                AppointmentCard(
                  appointment: a,
                  onContact: a.clinicPhone == null
                      ? null
                      : () => ExternalLauncher.call(a.clinicPhone!),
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

/// G2-CancelConfirm body. Pops `null` when dismissed, `true` when cancelled
/// and `false` when the request failed.
class _CancelDialogBody extends StatefulWidget {
  const _CancelDialogBody({required this.number, required this.onConfirm});

  final int number;
  final Future<bool> Function() onConfirm;

  @override
  State<_CancelDialogBody> createState() => _CancelDialogBodyState();
}

class _CancelDialogBodyState extends State<_CancelDialogBody> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final done = await widget.onConfirm();
    if (mounted) Navigator.pop(context, done);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          Text(
            context.l10n.appointmentsConfirmCancel,
            textAlign: TextAlign.center,
            style: AppText.h2,
          ),
          Text(
            context.l10n.commonApptHash(context.digits(widget.number)),
            textAlign: TextAlign.center,
            style: AppText.bodySoft,
          ),
          AppButton(
            context.l10n.appointmentsCancelAppointment,
            variant: AppButtonVariant.red,
            loading: _busy,
            onPressed: _confirm,
          ),
          AppButton(
            context.l10n.commonBack,
            variant: AppButtonVariant.ghost,
            disabled: _busy,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
