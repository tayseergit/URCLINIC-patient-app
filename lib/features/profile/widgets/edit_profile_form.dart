import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/models/patient.dart';
import '../cubit/profile_cubits.dart';

/// H2 body + "تحديث" bar, prefilled from the app-level profile. No field
/// validation; the button saves through [ProfileCubit] and returns to H1.
class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  late final _first = TextEditingController(text: widget.profile.firstName);
  late final _second = TextEditingController(text: widget.profile.secondName);
  late final _last = TextEditingController(text: widget.profile.lastName);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late DateTime _birth = widget.profile.birthDate;
  late Gender _gender = widget.profile.gender;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    _last.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final ok = await context.read<ProfileCubit>().update(
      UserProfile(
        firstName: _first.text.trim(),
        secondName: _second.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        birthDate: _birth,
        gender: _gender,
        unreadNotifications: widget.profile.unreadNotifications,
      ),
    );
    if (!mounted) return;
    if (ok) {
      context.pop();
    } else {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  Widget _text(
    String label,
    TextEditingController controller, {
    bool ltr = false,
  }) => AppField(
    label: label,
    required: true,
    child: AppTextField(controller: controller, hint: label, ltr: ltr),
  );

  Widget _group(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    final saving = context.select((ProfileCubit c) => c.state.saving);
    return Scaffold(
      bottomNavigationBar: AppBottomBar(
        child: AppButton(
          context.l10n.profileUpdate,
          loading: saving,
          onPressed: _save,
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            AppHeader(title: context.l10n.profileEditProfile),
            const SizedBox(height: AppSpacing.s24),
            _group([
              _text(context.l10n.commonFirstName, _first),
              _text(context.l10n.commonSecondName, _second),
              _text(context.l10n.commonLastName, _last),
            ]),
            const SizedBox(height: AppSpacing.s24),
            _group([
              _text(context.l10n.commonEmail, _email, ltr: true),
              AppField(
                label: context.l10n.commonPhone,
                required: true,
                child: AppPhoneField(controller: _phone),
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
        ),
      ),
    );
  }
}
