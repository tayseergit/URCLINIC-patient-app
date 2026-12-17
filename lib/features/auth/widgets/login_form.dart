

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/core/error/failure.dart';
import 'package:urclinic_patient_app/core/router/app_routes.dart';
import 'package:urclinic_patient_app/core/strings/app_strings.dart';
import 'package:urclinic_patient_app/core/theme/app_colors.dart';
import 'package:urclinic_patient_app/core/theme/app_dimens.dart';
import 'package:urclinic_patient_app/core/widgets/app_button.dart';
import 'package:urclinic_patient_app/core/widgets/app_field.dart';
import 'package:urclinic_patient_app/core/widgets/app_inputs.dart';
import 'package:urclinic_patient_app/features/auth/cubit/login_cubit.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';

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
        context.go(AppRoutes.home);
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
    final languageCode = Localizations.localeOf(context).languageCode;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failure.message(languageCode)),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmRestore() async {
    final cubit = context.read<LoginCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title:   Text('AuthStrings.restoreTitle'),
        content:   Text('AuthStrings.restoreBody'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AuthStrings.later),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('AuthStrings.restore'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await cubit.restoreAccount(email: _email.text, password: _password.text);
  }

  String? _emailError(LoginState state) => switch (state.emailIssue) {
    EmailIssue.empty => AuthStrings.emailRequired,
    EmailIssue.invalid => AuthStrings.emailInvalid,
    null => state.failure?.fieldErrors['email'],
  };

  String? _passwordError(LoginState state) => state.passwordMissing
      ? AuthStrings.passwordRequired
      : state.failure?.fieldErrors['password'];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: _onStateChanged,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          AppField(
            label: AppStrings.email,
            required: true,
            child: AppTextField(
              controller: _email,
              hint: AppStrings.email,
              keyboardType: TextInputType.emailAddress,
              errorText: _emailError(state),
              ltr: true,
            ),
          ),
          AppField(
            label: AppStrings.password,
            required: true,
            child: AppPasswordField(
              controller: _password,
              hint: AppStrings.password,
              errorText: _passwordError(state),
              onSubmitted: (_) => _submit(),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppLink(
              AuthStrings.forgotPassword,
              fontSize: 13.5,
              onTap: () => context.push(AppRoutes.forgotPassword),
            ),
          ),
          AppButton(
            state.isSubmitting ? AuthStrings.loggingIn : AuthStrings.login,
            onPressed: _submit,
            disabled: state.isSubmitting,
          ),
          AuthSwitchLine(
            prompt: AuthStrings.notMember,
            action: AuthStrings.createAccount,
            onTap: () => context.push(AppRoutes.signup),
          ),
        ],
      ),
    );
  }
}
