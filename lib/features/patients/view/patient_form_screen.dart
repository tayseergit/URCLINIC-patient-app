import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/patient_form_cubit.dart';
import '../../../core/l10n/l10n.dart';

/// H5 "إضافة مريض" (from H4, E3 booking or F1 emergency) and H6
/// "بيانات المريض". No validation; "حفظ" and back return to the screen
/// that opened it, like the demo.
class PatientFormScreen extends StatelessWidget {
  const PatientFormScreen({super.key, this.dependantId});

  /// Null = add (H5); set = edit (H6).
  final String? dependantId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => PatientFormCubit(
        c.read<ProfileRepository>(),
        dependantId: dependantId,
      ),
      child: BlocBuilder<PatientFormCubit, PatientFormState>(
        builder: (context, s) => Scaffold(
          bottomNavigationBar: AppBottomBar(
            child: AppButton(
              context.l10n.profileSave,
              onPressed: () => context.pop(),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: s.loaded
                ? _Form(state: s, editing: dependantId != null)
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.state, required this.editing});

  final PatientFormState state;
  final bool editing;

  Widget _text(String label, String? value) => AppField(
    label: label,
    required: true,
    child: AppTextField(initialValue: value, hint: label),
  );

  Future<void> _pickFiles(BuildContext context) async {
    final cubit = context.read<PatientFormCubit>();
    final source = await showPickSourceSheet(
      context,
      title: context.l10n.pickerAddFiles,
    );
    if (source != null) cubit.addFiles();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PatientFormCubit>();
    final d = state.dependant;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        AppHeader(
          title: editing
              ? context.l10n.profilePatientData
              : context.l10n.profileAddPatient,
        ),
        const SizedBox(height: AppSpacing.s16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            _text(context.l10n.commonFirstName, d?.firstName),
            _text(context.l10n.commonSecondName, d?.secondName),
            _text(context.l10n.commonLastName, d?.lastName),
            AppField(
              label: context.l10n.commonBirthDate,
              required: true,
              child: AppDateField(
                value: state.birthDate,
                onChanged: cubit.setBirthDate,
              ),
            ),
            AppField(
              label: context.l10n.commonGender,
              required: true,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppSegmented<Gender>(
                  full: false,
                  selected: state.gender,
                  onChanged: cubit.setGender,
                  options: [
                    (Gender.male, context.l10n.commonMale),
                    (Gender.female, context.l10n.commonFemale),
                  ],
                ),
              ),
            ),
            AppField(
              label: context.l10n.profileRelation,
              required: true,
              child: Builder(
                builder: (anchor) => AppSelectField(
                  placeholder: context.l10n.profileChoose,
                  value: state.relation,
                  icon: AppIcons.chevronDown,
                  onTap: () async {
                    final r = await showAppMenu<String>(
                      anchor,
                      selected: state.relation,
                      items: [for (final r in state.relations) (r, r)],
                    );
                    if (r != null) cubit.setRelation(r);
                  },
                ),
              ),
            ),
            AppField(
              label: context.l10n.profileContact,
              child: AppPhoneField(initialValue: d?.phone),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Text(
                  context.l10n.profileMedicalFiles,
                  style: AppText.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.inkSoft,
                  ),
                ),
                for (final f in state.files)
                  AppFileChip(name: f, onRemove: () => cubit.removeFile(f)),
                AppAddButton(
                  context.l10n.pickerAddFiles,
                  onPressed: () => _pickFiles(context),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
