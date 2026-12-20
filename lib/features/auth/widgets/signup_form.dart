import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/models/register_params.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_validator.dart';
import 'auth_widgets.dart';
import 'signup_issue_text.dart';

/// Signup inputs, terms checkbox and submit button.
/// Validation messages come from [SignupState.errors].
class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _keys = {for (final f in SignupField.values) f: GlobalKey()};

  /// Brings the first field (in form order) that has an error into view.
  void _scrollToFirstError(Map<SignupField, SignupIssue> errors) {
    for (final field in SignupField.values) {
      if (!errors.containsKey(field)) continue;
      final target = _keys[field]?.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final cubit = context.read<SignupCubit>();

    return BlocConsumer<SignupCubit, SignupState>(
      // Local validation (every press) and server errors (after the request).
      listenWhen: (a, b) =>
          (a.attempt != b.attempt) ||
          (a.status != b.status && b.status == SignupStatus.failure),
      listener: (context, state) => _scrollToFirstError(state.errors),
      builder: (context, state) {
        String? error(SignupField field) => state.errorFor(field, copy);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s24,
          children: [
            _Group([
              _NameField(
                key: _keys[SignupField.firstName],
                label: context.l10n.commonFirstName,
                controller: cubit.firstName,
                errorText: error(SignupField.firstName),
              ),
              _NameField(
                key: _keys[SignupField.middleName],
                label: context.l10n.authMiddleName,
                controller: cubit.middleName,
                errorText: error(SignupField.middleName),
              ),
              _NameField(
                key: _keys[SignupField.familyName],
                label: context.l10n.commonLastName,
                controller: cubit.familyName,
                errorText: error(SignupField.familyName),
              ),
            ]),
            _Group([
              AppField(
                key: _keys[SignupField.civilId],
                label: context.l10n.authCivilId,
                required: true,
                child: AppTextField(
                  controller: cubit.civilId,
                  hint: context.l10n.authCivilId,
                  keyboardType: TextInputType.number,
                  errorText: error(SignupField.civilId),
                  ltr: true,
                ),
              ),
              AppField(
                key: _keys[SignupField.email],
                label: context.l10n.authEmail,
                required: true,
                child: AppTextField(
                  controller: cubit.email,
                  hint: context.l10n.authEmail,
                  keyboardType: TextInputType.emailAddress,
                  errorText: error(SignupField.email),
                  ltr: true,
                ),
              ),
              AppField(
                key: _keys[SignupField.phone],
                label: context.l10n.commonPhone,
                required: true,
                child: AppPhoneField(
                  controller: cubit.phone,
                  errorText: error(SignupField.phone),
                ),
              ),
            ]),
            _Group([
              AppField(
                key: _keys[SignupField.birthDate],
                label: context.l10n.commonBirthDate,
                required: true,
                child: AppDateField(
                  value: state.birthDate,
                  placeholder: context.l10n.commonPickDate,
                  onChanged: cubit.setBirthDate,
                  errorText: error(SignupField.birthDate),
                ),
              ),
              AppField(
                key: _keys[SignupField.gender],
                label: context.l10n.commonGender,
                required: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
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
                    if (error(SignupField.gender) case final message?)
                      AppErrorText(message),
                  ],
                ),
              ),
            ]),
            AppField(
              key: _keys[SignupField.password],
              label: context.l10n.commonPassword,
              required: true,
              child: AppPasswordField(
                controller: cubit.password,
                hint: context.l10n.commonPassword,
                errorText: error(SignupField.password),
              ),
            ),
            Column(
              key: _keys[SignupField.terms],
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AgreeTermsCheckbox(
                  value: state.agreed,
                  onChanged: cubit.setAgreed,
                  onOpenTerms: () => context.push(AppRoutes.content),
                  onOpenPrivacy: () => context.push(AppRoutes.content),
                  agreePrefix: context.l10n.authAgreePrefix,
                  termsText: context.l10n.commonTerms,
                  andText: context.l10n.authSignupAnd,
                  privacyText: context.l10n.commonPrivacy,
                ),
                if (error(SignupField.terms) case final message?)
                  AppErrorText(message),
              ],
            ),
            AppButton(
              state.isSubmitting
                  ? context.l10n.authCreatingAccount
                  : context.l10n.authCreateAccount,
              onPressed: cubit.submit,
              disabled: state.isSubmitting,
            ),
          ],
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: children,
  );
}

class _NameField extends StatelessWidget {
  const _NameField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) => AppField(
    label: label,
    required: true,
    child: AppTextField(
      controller: controller,
      hint: label,
      errorText: errorText,
    ),
  );
}
