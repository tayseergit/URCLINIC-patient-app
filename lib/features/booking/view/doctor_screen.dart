import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/doctor.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../core/l10n/l10n.dart';

class DoctorCubit extends Cubit<Doctor?> {
  DoctorCubit(ClinicRepository repo, String id) : super(null) {
    repo.doctor(id).then(emit);
  }
}

/// E2-Doctor. "انستقرام" has no action in the demo.
class DoctorScreen extends StatelessWidget {
  const DoctorScreen({super.key, required this.doctorId, this.department});

  final String doctorId;
  final String? department;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => DoctorCubit(c.read<ClinicRepository>(), doctorId),
      child: BlocBuilder<DoctorCubit, Doctor?>(
        builder: (context, d) => Scaffold(
          bottomNavigationBar: AppBottomBar(
            child: AppButton(
              context.l10n.bookingBookAppointmentNow,
              onPressed: () => context.push(
                '${AppRoutes.booking}?doctor=$doctorId'
                '&dept=${Uri.encodeComponent(department ?? d?.specialty ?? '')}',
              ),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: d == null
                ? const SizedBox.shrink()
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    children: [
                      AppHeader(title: context.l10n.bookingDoctorDetails),
                      const SizedBox(height: AppSpacing.s16),
                      Column(
                        spacing: AppSpacing.s8,
                        children: [
                          const AppAvatar(large: true),
                          Text(
                            d.name,
                            style: AppText.title.copyWith(fontSize: 20),
                          ),
                          Text(
                            d.title,
                            style: AppText.body.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                          if (d.hasInstagram)
                            AppButton(
                              context.l10n.bookingInstagram,
                              small: true,
                              expand: false,
                              variant: AppButtonVariant.soft,
                              icon: AppIcons.instagram,
                            ),
                        ],
                      ),
                      if (d.about != null)
                        _section(context.l10n.bookingAboutMe, d.about!),
                      _section(context.l10n.commonSpecialty, d.specialty),
                      if (d.qualifications.isNotEmpty)
                        _section(
                          context.l10n.bookingQualification,
                          d.qualifications.join('\n'),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s16),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          Text(title, style: AppText.h2.copyWith(fontWeight: FontWeight.w600)),
          Text(body, style: AppText.bodySoft),
        ],
      ),
    ),
  );
}
