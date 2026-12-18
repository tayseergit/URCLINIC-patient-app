import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/doctor.dart';

/// E2 body: photo, name, title, about, specialty and qualifications.
/// "انستقرام" has no action in the demo.
class DoctorDetails extends StatelessWidget {
  const DoctorDetails({super.key, required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        AppHeader(title: context.l10n.bookingDoctorDetails),
        const SizedBox(height: AppSpacing.s16),
        Column(
          spacing: AppSpacing.s8,
          children: [
            AppAvatar(large: true, imageUrl: d.photoUrl),
            Text(d.name, style: AppText.title.copyWith(fontSize: 20)),
            Text(d.title, style: AppText.body.copyWith(color: AppColors.muted)),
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
        if (d.about != null) _Section(context.l10n.bookingAboutMe, d.about!),
        if (d.specialty.isNotEmpty)
          _Section(context.l10n.commonSpecialty, d.specialty),
        if (d.qualifications.isNotEmpty)
          _Section(
            context.l10n.bookingQualification,
            d.qualifications.join('\n'),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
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
