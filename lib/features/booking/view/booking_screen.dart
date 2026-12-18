import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/booking_cubit.dart';
import '../widgets/booking_form.dart';
import '../widgets/booking_skeleton.dart';

/// E3 booking form: E3-Day, E3-Time, E3-Dependants (+ X2 report picker,
/// X3 camera permission / denied).
class BookingScreen extends StatelessWidget {
  const BookingScreen({
    super.key,
    required this.clinicId,
    required this.departmentId,
    required this.doctorId,
    required this.department,
  });

  final String clinicId;

  /// Server id of the department (the booking's `specialityId`).
  final String? departmentId;
  final String doctorId;
  final String department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => BookingCubit(
        c.read<ClinicRepository>(),
        c.read<ProfileRepository>(),
        clinicId: clinicId,
        departmentId: departmentId,
        doctorId: doctorId,
      ),
      child: _BookingView(department: department),
    );
  }
}

class _BookingView extends StatelessWidget {
  const _BookingView({required this.department});

  final String department;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, s) => Scaffold(
        bottomNavigationBar: s.status == BookingStatus.ready
            ? AppBottomBar(
                child: AppButton(
                  context.l10n.bookingNext,
                  disabled: !s.canContinue,
                  onPressed: () async {
                    final slotTaken = await context.push<bool>(
                      AppRoutes.bookingSummary,
                      extra: cubit.draft(department: department),
                    );
                    // The summary found the time taken: show the times again.
                    if (slotTaken == true) cubit.reloadSelectedDay();
                  },
                ),
              )
            : null,
        body: SafeArea(
          bottom: false,
          child: switch (s.status) {
            BookingStatus.loading => const BookingSkeleton(),
            BookingStatus.failure => Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Center(
                child: AppErrorView(offline: s.offline, onRetry: cubit.load),
              ),
            ),
            BookingStatus.ready => BookingForm(state: s),
          },
        ),
      ),
    );
  }
}
