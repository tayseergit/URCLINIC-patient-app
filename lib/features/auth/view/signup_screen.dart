import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_validator.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/signup_form.dart';
import '../../../data/repositories/auth_repository.dart';
import 'otp_route_args.dart';
import '../../../core/l10n/l10n.dart';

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
    final cubit = context.read<SignupCubit>();

    return BlocListener<SignupCubit, SignupState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        final failure = state.failure;
        final challenge = state.challenge;

        if (state.status == SignupStatus.failure && failure != null) {
          // Field errors are shown under the fields, not in a SnackBar.
          if (state.errors.containsValue(SignupIssue.taken)) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(failure.message(context.l10n))),
            );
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
              AuthHeader(tagline: context.l10n.authTagline),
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
                    const SignupForm(),
                    AuthSwitchLine(
                      prompt: context.l10n.authSignupHaveAccount,
                      action: context.l10n.authLogin,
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
