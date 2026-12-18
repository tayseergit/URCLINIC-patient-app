import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/doctor_cubit.dart';
import '../widgets/doctor_details.dart';
import '../widgets/doctor_skeleton.dart';

/// E2-Doctor.
class DoctorScreen extends StatelessWidget {
  const DoctorScreen({
    super.key,
    required this.clinicId,
    required this.doctorId,
    required this.departmentId,
    this.department,
  });

  final String clinicId;
  final String doctorId;
  final String? departmentId;
  final String? department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => DoctorCubit(
        c.read<ClinicRepository>(),
        clinicId: clinicId,
        doctorId: doctorId,
      ),
      // The server sends both languages: switch the shown texts without a
      // new request when the app language changes.
      child: Builder(
        builder: (context) => BlocListener<AppLocaleCubit, Locale>(
          listenWhen: (a, b) => a.languageCode != b.languageCode,
          listener: (context, locale) =>
              context.read<DoctorCubit>().relocalize(locale.languageCode),
          child: _DoctorView(
            clinicId: clinicId,
            doctorId: doctorId,
            departmentId: departmentId,
            department: department,
          ),
        ),
      ),
    );
  }
}

class _DoctorView extends StatelessWidget {
  const _DoctorView({
    required this.clinicId,
    required this.doctorId,
    required this.departmentId,
    required this.department,
  });

  final String clinicId;
  final String doctorId;
  final String? departmentId;
  final String? department;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, s) {
        final doctor = s.doctor;
        return Scaffold(
          bottomNavigationBar: doctor == null
              ? null
              : AppBottomBar(
                  child: AppButton(
                    context.l10n.bookingBookAppointmentNow,
                    onPressed: () => context.push(
                      '${AppRoutes.booking}?clinic=$clinicId'
                      '&deptId=${departmentId ?? ''}'
                      '&doctor=$doctorId'
                      '&dept=${Uri.encodeComponent(department ?? doctor.specialty)}',
                    ),
                  ),
                ),
          body: SafeArea(
            bottom: false,
            child: switch (s.status) {
              DoctorStatus.loading => const DoctorSkeleton(),
              DoctorStatus.failure => Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Center(
                  child: AppErrorView(
                    offline: s.offline,
                    onRetry: context.read<DoctorCubit>().load,
                  ),
                ),
              ),
              DoctorStatus.ready => DoctorDetails(doctor: doctor!),
            },
          ),
        );
      },
    );
  }
}
