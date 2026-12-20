import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/insurance_company.dart';
import '../../../core/l10n/l10n.dart';

/// D2-Hours
Future<void> showHoursSheet(BuildContext context, Clinic clinic) {
  return showAppSheet<void>(
    context,
    title: context.l10n.clinicHoursTitle,
    builder: (_) => SingleChildScrollView(
      child: AppKeyValue([
        for (final d in clinic.workingHours)
          (
            d.day,
            Text(
              d.isClosed ? context.l10n.clinicClosed : d.periods.join('\n'),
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
    title: context.l10n.commonAddress,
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
        AppButton(
          context.l10n.clinicGoogleMaps,
          variant: AppButtonVariant.soft,
          icon: AppIcons.map,
          onPressed: clinic.mapsUrl == null
              ? null
              : () => ExternalLauncher.maps(clinic.mapsUrl!),
        ),
      ],
    ),
  );
}

/// D4-Insurance
Future<void> showInsuranceSheet(
  BuildContext context,
  List<InsuranceCompany> insurers,
) {
  return showAppSheet<void>(
    context,
    title: context.l10n.clinicInsurersTitle,
    builder: (_) => SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          Column(
            children: [
              for (final company in insurers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
                  child: Row(
                    spacing: AppSpacing.s12,
                    children: [
                      Semantics(
                        image: true,
                        label: context.l10n.clinicInsurerLogo(company.name),
                        child: Container(
                          width: 52,
                          height: 52,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: AppColors.page,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          // No logo yet = the plain placeholder box.
                          child: company.logoUrl == null
                              ? null
                              : Image.network(
                                  company.logoUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                        ),
                      ),
                      Expanded(
                        child: Text(company.name, style: AppText.bodyStrong),
                      ),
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
          AppAlert(
            info: true,
            icon: AppIcons.info,
            text: context.l10n.clinicCoverageNote,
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
            context.l10n.clinicServicesList(
              context.joinList(department.services),
            ),
            style: AppText.bodySoft,
          ),
          AppButton(
            context.l10n.clinicChooseDoctor,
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
