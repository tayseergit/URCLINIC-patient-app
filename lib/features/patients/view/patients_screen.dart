import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_header.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/patients_cubit.dart';
import '../widgets/patients_list.dart';
import '../widgets/patients_skeleton.dart';

/// H4 "إدارة المريض": dependants → H6, "إضافة مريض" → H5.
class PatientsScreen extends StatelessWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => PatientsCubit(c.read<ProfileRepository>()),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<PatientsCubit, PatientsState>(
            builder: (context, s) => ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                AppHeader(title: context.l10n.profileManagePatients),
                const SizedBox(height: AppSpacing.s16),
                switch (s.status) {
                  PatientsStatus.loading => const PatientsSkeleton(),
                  PatientsStatus.failure => AppErrorView(
                    offline: s.offline,
                    onRetry: context.read<PatientsCubit>().load,
                  ),
                  PatientsStatus.ready => PatientsList(
                    items: s.items,
                    onChanged: context.read<PatientsCubit>().load,
                  ),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}
