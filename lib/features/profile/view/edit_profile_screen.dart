import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../../../core/l10n/l10n.dart';

/// H2 edit profile, prefilled. No validation; "تحديث" returns to H1.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ProfileCubit(c.read<ProfileRepository>()),
      child: BlocBuilder<ProfileCubit, UserProfile?>(
        builder: (context, p) => Scaffold(
          bottomNavigationBar: AppBottomBar(
            child: AppButton(
              context.l10n.profileUpdate,
              onPressed: () => context.pop(),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: p == null ? const SizedBox.shrink() : _Form(profile: p),
          ),
        ),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.profile});

  final UserProfile profile;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late DateTime _birth = widget.profile.birthDate;
  late Gender _gender = widget.profile.gender;

  Widget _text(String label, String value, {bool ltr = false}) => AppField(
    label: label,
    required: true,
    child: AppTextField(initialValue: value, hint: label, ltr: ltr),
  );

  Widget _group(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        AppHeader(title: context.l10n.profileEditProfile),
        const SizedBox(height: AppSpacing.s24),
        _group([
          _text(context.l10n.commonFirstName, p.firstName),
          _text(context.l10n.commonSecondName, p.secondName),
          _text(context.l10n.commonLastName, p.lastName),
        ]),
        const SizedBox(height: AppSpacing.s24),
        _group([
          _text(context.l10n.commonEmail, p.email, ltr: true),
          AppField(
            label: context.l10n.commonPhone,
            required: true,
            child: AppPhoneField(initialValue: p.phone),
          ),
        ]),
        const SizedBox(height: AppSpacing.s24),
        _group([
          AppField(
            label: context.l10n.commonBirthDate,
            required: true,
            child: AppDateField(
              value: _birth,
              onChanged: (d) => setState(() => _birth = d),
            ),
          ),
          AppField(
            label: context.l10n.commonGender,
            required: true,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppSegmented<Gender>(
                full: false,
                selected: _gender,
                onChanged: (g) => setState(() => _gender = g),
                options: [
                  (Gender.male, context.l10n.commonMale),
                  (Gender.female, context.l10n.commonFemale),
                ],
              ),
            ),
          ),
        ]),
      ],
    );
  }
}
