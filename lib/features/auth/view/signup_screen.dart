import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';

import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_inputs.dart';
import '../cubit/signup_cubit.dart';
import '../domain/entities/register_params.dart';
import '../domain/repositories/auth_repository.dart';
import '../widgets/auth_widgets.dart';
import 'otp_route_args.dart';

/// Patient account registration.
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => SignupCubit(c.read<AuthRepository>()),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatelessWidget {
  const _SignupView();

  @override
  Widget build(BuildContext context) {
    final text = context.watch<AppLocaleCubit>().text;
    final cubit = context.read<SignupCubit>();

    return BlocListener<SignupCubit, SignupState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        final failure = state.failure;
        final challenge = state.challenge;

        if (state.status == SignupStatus.failure && failure != null) {
          final key = failure.code == 'validation'
              ? 'errors.validation'
              : failure.localizationKey;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(text(key))));
        } else if (state.status == SignupStatus.success && challenge != null) {
          context.push(
            AppRoutes.otp,
            extra: OtpRouteArgs(
              phone: cubit.phone.text.trim(),
              challenge: challenge,
            ),
          );
        }
      },
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              AuthHeader(tagline: text('auth.signup.tagline')),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s24,
                  AppSpacing.s16,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s24,
                  children: [
                    _Group([
                      _NameField(
                        text('auth.signup.firstName'),
                        cubit.firstName,
                      ),
                      _NameField(
                        text('auth.signup.middleName'),
                        cubit.middleName,
                      ),
                      _NameField(
                        text('auth.signup.familyName'),
                        cubit.familyName,
                      ),
                    ]),
                    _Group([
                      AppField(
                        label: text('auth.signup.civilId'),
                        required: true,
                        child: AppTextField(
                          controller: cubit.civilId,
                          hint: text('auth.signup.civilId'),
                          keyboardType: TextInputType.number,
                          ltr: true,
                        ),
                      ),
                      AppField(
                        label: text('auth.signup.email'),
                        required: true,
                        child: AppTextField(
                          controller: cubit.email,
                          hint: text('auth.signup.email'),
                          keyboardType: TextInputType.emailAddress,
                          ltr: true,
                        ),
                      ),
                      AppField(
                        label: text('auth.signup.phone'),
                        required: true,
                        child: AppPhoneField(controller: cubit.phone),
                      ),
                    ]),
                    BlocBuilder<SignupCubit, SignupState>(
                      builder: (context, state) => _Group([
                        AppField(
                          label: text('auth.signup.birthDate'),
                          required: true,
                          child: AppDateField(
                            value: state.birthDate,
                            placeholder: text('auth.signup.pickDate'),
                            onChanged: cubit.setBirthDate,
                          ),
                        ),
                        AppField(
                          label: text('auth.signup.gender'),
                          required: true,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: AppSegmented<Gender>(
                              full: false,
                              selected: state.gender,
                              onChanged: cubit.setGender,
                              options: [
                                (Gender.male, text('auth.signup.male')),
                                (Gender.female, text('auth.signup.female')),
                              ],
                            ),
                          ),
                        ),
                      ]),
                    ),
                    AppField(
                      label: text('auth.signup.password'),
                      required: true,
                      child: AppPasswordField(
                        controller: cubit.password,
                        hint: text('auth.signup.password'),
                      ),
                    ),
                    BlocBuilder<SignupCubit, SignupState>(
                      buildWhen: (a, b) => a.agreed != b.agreed,
                      builder: (context, state) => AgreeTermsCheckbox(
                        value: state.agreed,
                        onChanged: cubit.setAgreed,
                        onOpenTerms: () => context.push(AppRoutes.content),
                        onOpenPrivacy: () => context.push(AppRoutes.content),
                        agreePrefix: text('auth.signup.agreePrefix'),
                        termsText: text('auth.signup.terms'),
                        andText: text('auth.signup.and'),
                        privacyText: text('auth.signup.privacy'),
                      ),
                    ),
                    BlocBuilder<SignupCubit, SignupState>(
                      builder: (context, state) => AppButton(
                        state.isSubmitting
                            ? text('auth.signup.creatingAccount')
                            : text('auth.signup.createAccount'),
                        onPressed: cubit.submit,
                        disabled: state.isSubmitting,
                      ),
                    ),
                    AuthSwitchLine(
                      prompt: text('auth.signup.haveAccount'),
                      action: text('auth.signup.login'),
                      onTap: () => context.go(AppRoutes.login),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
  const _NameField(this.label, this.controller);

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => AppField(
    label: label,
    required: true,
    child: AppTextField(controller: controller, hint: label),
  );
}