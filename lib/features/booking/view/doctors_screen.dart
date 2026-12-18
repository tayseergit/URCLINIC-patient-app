import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/doctor.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../core/l10n/l10n.dart';

/// Loads the doctors of a department (E1).
class DoctorsCubit extends Cubit<List<Doctor>> {
  DoctorsCubit(ClinicRepository repo, {String? department}) : super(const []) {
    repo.doctors(clinicId: 'c1', department: department).then(emit);
  }
}

/// E1-Doctors: doctors of a department with "احجز الآن" / "عن الطبيب".
class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key, required this.department});

  final String department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          DoctorsCubit(c.read<ClinicRepository>(), department: department),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<DoctorsCubit, List<Doctor>>(
            builder: (context, doctors) => ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                AppHeader(title: department),
                for (final d in doctors) ...[
                  const SizedBox(height: AppSpacing.s16),
                  _DoctorCard(
                    doctor: d,
                    onBook: () => context.push(
                      '${AppRoutes.booking}?doctor=${d.id}'
                      '&dept=${Uri.encodeComponent(department)}',
                    ),
                    onAbout: () => context.push(
                      '${AppRoutes.doctor}?id=${d.id}'
                      '&dept=${Uri.encodeComponent(department)}',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.doctor, this.onBook, this.onAbout});

  final Doctor doctor;
  final VoidCallback? onBook;
  final VoidCallback? onAbout;

  @override
  Widget build(BuildContext context) {
    final line = AppText.body.copyWith(
      fontSize: 13,
      height: 1.65,
      color: AppColors.inkSoft,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s12,
            children: [
              const AppAvatar(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(doctor.name, style: AppText.bodyStrong),
                    Text(doctor.title, style: line),
                    if (doctor.services.isNotEmpty)
                      Text(
                        context.l10n.clinicServicesList(
                          context.joinList(doctor.services),
                        ),
                        style: line,
                      ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: AppButton(
                  context.l10n.bookingBookNow,
                  small: true,
                  onPressed: onBook,
                ),
              ),
              Expanded(
                child: AppButton(
                  context.l10n.bookingAboutDoctor,
                  small: true,
                  variant: AppButtonVariant.soft,
                  onPressed: onAbout,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
