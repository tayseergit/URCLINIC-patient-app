import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../reports/widgets/reports_section.dart';
import '../cubit/profile_cubits.dart';
import '../../../core/l10n/l10n.dart';

/// H3-Medical-Empty / H3-Medical-Filled.
class MedicalScreen extends StatelessWidget {
  const MedicalScreen({super.key, this.filled = false});

  /// Opens in the filled state (placeholder link to H3-Medical-Filled).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => MedicalCubit(c.read<ProfileRepository>(), filled: filled),
      child: BlocBuilder<MedicalCubit, MedicalState>(
        builder: (context, s) {
          final cubit = context.read<MedicalCubit>();
          return Scaffold(
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.s16),
                children: [
                  AppHeader(title: context.l10n.profileMedical),
                  const SizedBox(height: AppSpacing.s16),
                  AppAlert(
                    text: context.l10n.profileMedicalNote,
                    icon: AppIcons.info,
                    info: true,
                    showIcon: false,
                  ),
                  for (final q in s.answers.entries) ...[
                    const SizedBox(height: AppSpacing.s16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.s10,
                        children: [
                          Text(
                            q.key,
                            style: AppText.body.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          AppSegmented<bool>(
                            full: false,
                            selected: q.value,
                            onChanged: (v) => cubit.answer(q.key, v),
                            options: [
                              (true, context.l10n.profileYes),
                              (false, context.l10n.profileNo),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s16),
                  ReportsSection(
                    dependantId: null,
                    title: context.l10n.profileDocuments,
                    addLabel: context.l10n.pickerAddFiles,
                    showFormatsHint: true,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
