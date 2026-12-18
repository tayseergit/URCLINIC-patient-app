import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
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
import '../cubit/patient_form_cubit.dart';

/// H5 / H6 fields: names, civil id, birth date, gender, relation, files.
class PatientForm extends StatelessWidget {
  const PatientForm({super.key, required this.state, required this.editing});

  final PatientFormState state;
  final bool editing;

  /// First server message for [key] (e.g. `name.first`), if any.
  String? _error(String key) => state.failure?.fieldErrors[key];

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
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        AppHeader(
          title: editing ? l10n.profilePatientData : l10n.profileAddPatient,
        ),
        const SizedBox(height: AppSpacing.s16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            AppField(
              label: l10n.commonFirstName,
              required: true,
              child: AppTextField(
                initialValue: state.firstName,
                hint: l10n.commonFirstName,
                onChanged: cubit.setFirstName,
                errorText: _error('name.first'),
              ),
            ),
            AppField(
              label: l10n.commonSecondName,
              required: true,
              child: AppTextField(
                initialValue: state.secondName,
                hint: l10n.commonSecondName,
                onChanged: cubit.setSecondName,
                errorText: _error('name.middle'),
              ),
            ),
            AppField(
              label: l10n.commonLastName,
              required: true,
              child: AppTextField(
                initialValue: state.lastName,
                hint: l10n.commonLastName,
                onChanged: cubit.setLastName,
                errorText: _error('name.family'),
              ),
            ),
            AppField(
              label: l10n.authCivilId,
              required: true,
              child: AppTextField(
                initialValue: state.civilId,
                hint: l10n.authCivilId,
                keyboardType: TextInputType.number,
                maxLength: 12,
                ltr: true,
                onChanged: cubit.setCivilId,
                errorText: _error('civilId'),
              ),
            ),
            AppField(
              label: l10n.commonBirthDate,
              required: true,
              child: AppDateField(
                value: state.birthDate,
                onChanged: cubit.setBirthDate,
                errorText: _error('birthDate'),
              ),
            ),
            AppField(
              label: l10n.commonGender,
              required: true,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppSegmented<Gender>(
                  full: false,
                  selected: state.gender,
                  onChanged: cubit.setGender,
                  options: [
                    (Gender.male, l10n.commonMale),
                    (Gender.female, l10n.commonFemale),
                  ],
                ),
              ),
            ),
            AppField(
              label: l10n.profileRelation,
              required: true,
              child: Builder(
                builder: (anchor) => AppSelectField(
                  placeholder: l10n.profileChoose,
                  value: state.relationship?.label(l10n),
                  icon: AppIcons.chevronDown,
                  onTap: () async {
                    final r = await showAppMenu<Relationship>(
                      anchor,
                      selected: state.relationship,
                      items: [
                        for (final r in Relationship.values) (r, r.label(l10n)),
                      ],
                    );
                    if (r != null) cubit.setRelationship(r);
                  },
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Text(
                  l10n.profileMedicalFiles,
                  style: AppText.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.inkSoft,
                  ),
                ),
                for (final f in state.files)
                  AppFileChip(name: f, onRemove: () => cubit.removeFile(f)),
                AppAddButton(
                  l10n.pickerAddFiles,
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
