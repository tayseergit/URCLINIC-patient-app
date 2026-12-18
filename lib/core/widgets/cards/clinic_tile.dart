import 'package:flutter/material.dart';

import '../../../data/models/clinic.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../app_controls.dart';
import '../app_icon.dart';
import '../app_surfaces.dart';
import '../../l10n/l10n.dart';

/// Clinic row (`.up-clinic`): thumb, name, orange offer line, tags.
class ClinicTile extends StatelessWidget {
  const ClinicTile({super.key, required this.clinic, this.onTap});

  final Clinic clinic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            const AppThumb(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  Text(
                    clinic.label,
                    style: AppText.bodyStrong.copyWith(height: 1.45),
                  ),
                  if (clinic.offerLine != null)
                    Text(
                      clinic.offerLine!,
                      style: AppText.caption.copyWith(color: AppColors.orange),
                    ),
                  if (clinic.emergency || clinic.acceptsInsurance)
                    Wrap(
                      spacing: AppSpacing.s6,
                      runSpacing: AppSpacing.s6,
                      children: [
                        if (clinic.emergency)
                          AppTag(
                            context.l10n.commonEmergency,
                            tone: AppTagTone.emergency,
                          ),
                        if (clinic.acceptsInsurance)
                          AppTag(
                            context.l10n.commonInsurance,
                            tone: AppTagTone.insurance,
                            icon: AppIcons.shield,
                            iconFilled: true,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
