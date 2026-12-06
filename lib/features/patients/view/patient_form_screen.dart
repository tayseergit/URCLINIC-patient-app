import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/strings/app_strings.dart';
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
              ProfileStrings.save,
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
      title: PickerStrings.addFiles,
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
              ? ProfileStrings.patientData
              : ProfileStrings.addPatient,
        ),
        const SizedBox(height: AppSpacing.s16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            _text(AppStrings.firstName, d?.firstName),
            _text(AppStrings.secondName, d?.secondName),
            _text(AppStrings.lastName, d?.lastName),
            AppField(
              label: AppStrings.birthDate,
              required: true,
              child: AppDateField(
                value: state.birthDate,
                onChanged: cubit.setBirthDate,
              ),
            ),
            AppField(
              label: AppStrings.gender,
              required: true,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppSegmented<Gender>(
                  full: false,
                  selected: state.gender,
                  onChanged: cubit.setGender,
                  options: const [
                    (Gender.male, AppStrings.male),
                    (Gender.female, AppStrings.female),
                  ],
                ),
              ),
            ),
            AppField(
              label: ProfileStrings.relation,
              required: true,
              child: Builder(
                builder: (anchor) => AppSelectField(
                  placeholder: ProfileStrings.choose,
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
              label: ProfileStrings.contact,
              child: AppPhoneField(initialValue: d?.phone),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Text(
                  ProfileStrings.medicalFiles,
                  style: AppText.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.inkSoft,
                  ),
                ),
                for (final f in state.files)
                  AppFileChip(name: f, onRemove: () => cubit.removeFile(f)),
                AppAddButton(
                  PickerStrings.addFiles,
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
