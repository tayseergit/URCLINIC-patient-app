import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/doctor.dart';

/// One doctor of E1 with "احجز الآن" / "عن الطبيب".
class DoctorCard extends StatelessWidget {
  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onBook,
    required this.onAbout,
  });

  final Doctor doctor;
  final VoidCallback onBook;
  final VoidCallback onAbout;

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
              AppAvatar(imageUrl: doctor.photoUrl),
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
