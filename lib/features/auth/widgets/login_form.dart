

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/core/error/failure.dart';
import 'package:urclinic_patient_app/core/locale/app_locale_cubit.dart';
import 'package:urclinic_patient_app/core/router/app_routes.dart';
import 'package:urclinic_patient_app/core/strings/auth_localizations.dart';
import 'package:urclinic_patient_app/core/theme/app_colors.dart';
import 'package:urclinic_patient_app/core/theme/app_dimens.dart';
import 'package:urclinic_patient_app/core/widgets/app_button.dart';
import 'package:urclinic_patient_app/core/widgets/app_field.dart';
import 'package:urclinic_patient_app/core/widgets/app_inputs.dart';
import 'package:urclinic_patient_app/features/auth/cubit/login_cubit.dart';
import 'package:urclinic_patient_app/features/auth/cubit/auth_session_cubit.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_widgets.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    switch (state.status) {
      case LoginStatus.success:
        final account = state.account;
        if (account != null) {
          context.read<AuthSessionCubit>().authenticate(account);
          context.go(AppRoutes.home);
        }
      case LoginStatus.failure:
        final failure = state.failure!;
        if (failure.code == 'deletion_pending') {
          _confirmRestore();
        } else if (failure.fieldErrors['email'] == null &&
            failure.fieldErrors['password'] == null) {
          _showError(failure);
        }
      case LoginStatus.idle:
      case LoginStatus.submitting:
        break;
    }
  }

  void _showError(Failure failure) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.read<AppLocaleCubit>().text(failure.localizationKey)),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmRestore() async {
    final cubit = context.read<LoginCubit>();
    final copy = AuthLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(copy.restoreTitle),
        content: Text(copy.restoreBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(copy.later),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(copy.restore),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await cubit.restoreAccount(email: _email.text, password: _password.text);
  }

  String? _emailError(LoginState state, AuthLocalizations copy) =>
      switch (state.emailIssue) {
        EmailIssue.empty => copy.emailRequired,
        EmailIssue.invalid => copy.emailInvalid,
        null => state.failure?.fieldErrors['email'],
      };

  String? _passwordError(LoginState state, AuthLocalizations copy) =>
      state.passwordMissing
          ? copy.passwordRequired
          : state.failure?.fieldErrors['password'];

  @override
  Widget build(BuildContext context) {
    final copy = AuthLocalizations.of(context);
    return BlocConsumer<LoginCubit, LoginState>(
      listener: _onStateChanged,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          AppField(
            label: copy.email,
            required: true,
            child: AppTextField(
              controller: _email,
              hint: copy.email,
              keyboardType: TextInputType.emailAddress,
              errorText: _emailError(state, copy),
              ltr: true,
            ),
          ),
          AppField(
            label: copy.password,
            required: true,
            child: AppPasswordField(
              controller: _password,
              hint: copy.password,
              errorText: _passwordError(state, copy),
              onSubmitted: (_) => _submit(),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppLink(
              copy.forgotPassword,
              fontSize: 13.5,
              onTap: () => context.push(AppRoutes.forgotPassword),
            ),
          ),
          Row(
            spacing: AppSpacing.s10,
            children: [
              Expanded(
                child: AppButton(
                  state.isSubmitting ? copy.loggingIn : copy.login,
                  onPressed: _submit,
                  disabled: state.isSubmitting,
                ),
              ),
              const SocialButton.apple(),
              const SocialButton.google(),
            ],
          ),
          AuthSwitchLine(
            prompt: copy.notMember,
            action: copy.createAccount,
            onTap: () => context.push(AppRoutes.signup),
          ),
        ],
      ),
    );
  }
}
