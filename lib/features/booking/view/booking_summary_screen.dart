import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/booking_summary_cubit.dart';
import '../widgets/booking_success_card.dart';
import '../widgets/booking_summary_card.dart';

/// E4-Summary / E4-Summary-Dependant. "تأكيد الحجز" books; if the time was
/// taken meanwhile it goes back to the form with a message.
class BookingSummaryScreen extends StatelessWidget {
  const BookingSummaryScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          BookingSummaryCubit(c.read<AppointmentRepository>(), draft),
      child: _SummaryView(draft: draft),
    );
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({required this.draft});

  final BookingDraft draft;

  void _onState(BuildContext context, BookingSummaryState s) {
    switch (s.status) {
      case BookingSummaryStatus.success:
        context.go(AppRoutes.bookingSuccess, extra: (draft, s.number!));
      case BookingSummaryStatus.failure:
        showAppToast(context, s.failure!.message(context.l10n));
        // Back to the form, which shows the times again.
        if (s.slotTaken) context.pop(true);
      case BookingSummaryStatus.idle:
      case BookingSummaryStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingSummaryCubit, BookingSummaryState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: _onState,
      builder: (context, s) => Scaffold(
        bottomNavigationBar: AppBottomBar(
          child: AppButton(
            context.l10n.bookingConfirm,
            onPressed: context.read<BookingSummaryCubit>().confirm,
            disabled: s.isSubmitting,
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              AppHeader(title: context.l10n.bookingSummaryTitle),
              const SizedBox(height: AppSpacing.s16),
              BookingSummaryCard(draft: draft),
            ],
          ),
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
            BookingSuccessCard(draft: draft, number: number),
          ],
        ),
      ),
    );
  }
}
