import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/models/clinic.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/emergency_cubit.dart';

/// F1-Me / F1-Dependant: "حجز طوارئ" sheet over the clinic page.
///
/// The sheet stays open under F2 so that "رجوع" there returns to it,
/// like the demo (F2 → F1-Me).
Future<void> showEmergencySheet(BuildContext context, Clinic clinic) {
  final profile = context.read<ProfileRepository>();
  return showAppSheet<void>(
    context,
    title: EmergencyStrings.sheetTitle,
    builder: (_) => BlocProvider(
      create: (_) => EmergencyCubit(profile),
      child: _EmergencySheetBody(clinic: clinic),
    ),
  );
}

class _EmergencySheetBody extends StatelessWidget {
  const _EmergencySheetBody({required this.clinic});

  final Clinic clinic;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EmergencyCubit>();
    return BlocBuilder<EmergencyCubit, EmergencyState>(
      builder: (context, s) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(clinic.label, style: AppText.bodySoft),
          const SizedBox(height: AppSpacing.s14),
          Text(EmergencyStrings.bookingFor, style: AppText.h2),
          const SizedBox(height: AppSpacing.s10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              AppOption(
                label: BookingStrings.me,
                selected: s.dependant == null,
                background: AppColors.page,
                onTap: cubit.selectMe,
              ),
              for (final d in s.dependants)
                AppOption(
                  label: d.displayName,
                  selected: d == s.dependant,
                  background: AppColors.page,
                  onTap: () => cubit.selectDependant(d),
                  trailing: AppTag(d.relation, tone: AppTagTone.dependant),
                ),
              AppAddButton(
                BookingStrings.addPatient,
                onPressed: () =>
                    context.push('${AppRoutes.addPatient}?from=emergency'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          AppButton(
            EmergencyStrings.book,
            variant: AppButtonVariant.red,
            onPressed: () => context.push(
              AppRoutes.emergencySummary,
              extra: cubit.draft(clinic),
            ),
          ),
        ],
      ),
    );
  }
}
