import 'package:flutter/material.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/clinic.dart';

/// D2-Hours
Future<void> showHoursSheet(BuildContext context, Clinic clinic) {
  return showAppSheet<void>(
    context,
    title: ClinicStrings.hoursTitle,
    builder: (_) => SingleChildScrollView(
      child: AppKeyValue([
        for (final d in clinic.workingHours)
          (
            d.day,
            Text(
              d.isClosed ? ClinicStrings.closed : d.periods.join('\n'),
              style: AppText.body.copyWith(
                fontWeight: d.isClosed ? FontWeight.w500 : FontWeight.w600,
                color: d.isClosed ? AppColors.muted : AppColors.ink,
              ),
            ),
          ),
      ]),
    ),
  );
}

/// D3-Address. "موقع خرائط جوجل" has no action in the demo.
Future<void> showAddressSheet(BuildContext context, Clinic clinic) {
  return showAppSheet<void>(
    context,
    title: ClinicStrings.address,
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: AppIcon(AppIcons.pin, color: AppColors.blue),
            ),
            Expanded(
              child: Text(
                clinic.address ?? '',
                style: AppText.body.copyWith(fontSize: 15, height: 1.7),
              ),
            ),
          ],
        ),
        const AppButton(
          ClinicStrings.googleMaps,
          variant: AppButtonVariant.soft,
          icon: AppIcons.map,
        ),
      ],
    ),
  );
}

/// D4-Insurance
Future<void> showInsuranceSheet(BuildContext context, Clinic clinic) {
  return showAppSheet<void>(
    context,
    title: ClinicStrings.insurersTitle,
    builder: (_) => SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          Column(
            children: [
              for (final name in clinic.insurers)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s10,
                  ),
                  child: Row(
                    spacing: AppSpacing.s12,
                    children: [
                      Semantics(
                        image: true,
                        label: ClinicStrings.insurerLogo(name),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.page,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
                      Expanded(child: Text(name, style: AppText.bodyStrong)),
                      const AppIcon(
                        AppIcons.check,
                        strokeWidth: 2.4,
                        color: AppColors.green,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const AppAlert(
            info: true,
            icon: AppIcons.info,
            text: ClinicStrings.coverageNote,
            showIcon: false,
          ),
        ],
      ),
    ),
  );
}

/// Department card (`.up-card` in "الأقسام") with "اختر الطبيب".
class DepartmentCard extends StatelessWidget {
  const DepartmentCard({super.key, required this.department, this.onChoose});

  final Department department;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s10,
        children: [
          Text(
            department.name,
            style: AppText.h2.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            ClinicStrings.services(department.services),
            style: AppText.bodySoft,
          ),
          AppButton(
            ClinicStrings.chooseDoctor,
            variant: AppButtonVariant.soft,
            small: true,
            expand: false,
            onPressed: onChoose,
          ),
        ],
      ),
    );
  }
}
