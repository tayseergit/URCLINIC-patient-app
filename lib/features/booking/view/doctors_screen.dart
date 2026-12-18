import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_header.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/doctors_cubit.dart';
import '../widgets/doctor_card.dart';
import '../widgets/doctors_skeleton.dart';

/// E1-Doctors: doctors of a department with "احجز الآن" / "عن الطبيب".
class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({
    super.key,
    required this.clinicId,
    required this.departmentId,
    required this.department,
  });

  final String clinicId;

  /// Server id of the department; null shows every doctor (mock flows).
  final String? departmentId;

  /// Department name, shown as the title.
  final String department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => DoctorsCubit(
        c.read<ClinicRepository>(),
        clinicId: clinicId,
        departmentId: departmentId,
      ),
      // The server sends both languages: switch the shown texts without a
      // new request when the app language changes.
      child: Builder(
        builder: (context) => BlocListener<AppLocaleCubit, Locale>(
          listenWhen: (a, b) => a.languageCode != b.languageCode,
          listener: (context, locale) =>
              context.read<DoctorsCubit>().relocalize(locale.languageCode),
          child: _DoctorsView(
            clinicId: clinicId,
            departmentId: departmentId,
            department: department,
          ),
        ),
      ),
    );
  }
}

class _DoctorsView extends StatelessWidget {
  const _DoctorsView({
    required this.clinicId,
    required this.departmentId,
    required this.department,
  });

  final String clinicId;
  final String? departmentId;
  final String department;

  /// Query shared by the doctor and booking routes.
  String get _query =>
      'clinic=$clinicId&deptId=${departmentId ?? ''}'
      '&dept=${Uri.encodeComponent(department)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DoctorsCubit, DoctorsState>(
          builder: (context, s) => ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              AppHeader(title: department),
              const SizedBox(height: AppSpacing.s16),
              switch (s.status) {
                DoctorsStatus.loading => const DoctorsSkeleton(),
                DoctorsStatus.failure => AppErrorView(
                  offline: s.offline,
                  onRetry: context.read<DoctorsCubit>().load,
                ),
                DoctorsStatus.ready => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    for (final d in s.doctors)
                      DoctorCard(
                        doctor: d,
                        onBook: () => context.push(
                          '${AppRoutes.booking}?$_query&doctor=${d.id}',
                        ),
                        onAbout: () => context.push(
                          '${AppRoutes.doctor}?$_query&id=${d.id}',
                        ),
                      ),
                  ],
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
