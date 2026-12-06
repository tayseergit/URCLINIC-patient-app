import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

class PatientsCubit extends Cubit<List<Dependant>> {
  PatientsCubit(ProfileRepository repo) : super(const []) {
    repo.dependants().then((d) {
      if (!isClosed) emit(d);
    });
  }
}

/// H4 "إدارة المريض": dependants → H6, "إضافة مريض" → H5.
class PatientsScreen extends StatelessWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => PatientsCubit(c.read<ProfileRepository>()),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<PatientsCubit, List<Dependant>>(
            builder: (context, list) => ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                const AppHeader(title: ProfileStrings.managePatients),
                const SizedBox(height: AppSpacing.s16),
                if (list.isNotEmpty) ...[
                  AppList(
                    children: [
                      for (final d in list)
                        AppListItem(
                          title: d.displayName,
                          icon: AppIcons.user,
                          trailing: AppTag(
                            d.relation,
                            tone: AppTagTone.dependant,
                          ),
                          onTap: () => context.push(
                            '${AppRoutes.patientData}?id=${d.id}',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                ],
                AppButton(
                  ProfileStrings.addPatient,
                  icon: AppIcons.plus,
                  onPressed: () => context.push(AppRoutes.addPatient),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
