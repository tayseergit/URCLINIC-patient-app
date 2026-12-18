import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/repositories/auth_repository.dart';
import '../cubit/forgot_password_cubit.dart';
import '../widgets/auth_widgets.dart';
import '../../../core/l10n/l10n.dart';

/// A7-Email (enter email) and A7-Sent ([sentTo] set: confirmation).
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key, this.sentTo});

  final String? sentTo;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ForgotPasswordCubit(c.read<AuthRepository>()),
      child: _ForgotView(sentTo: sentTo),
    );
  }
}

class _ForgotView extends StatefulWidget {
  const _ForgotView({this.sentTo});

  final String? sentTo;

  @override
  State<_ForgotView> createState() => _ForgotViewState();
}

class _ForgotViewState extends State<_ForgotView> {
  late final _email = TextEditingController(text: widget.sentTo);

  bool get _sent => widget.sentTo != null;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordCubit>().send(_email.text);
  }

  void _onStateChanged(BuildContext context, ForgotPasswordState state) {
    if (state.status == ForgotPasswordStatus.success) {
      context.push(AppRoutes.forgotPasswordSent, extra: _email.text.trim());
      return;
    }

    final failure = state.failure;
    if (state.status != ForgotPasswordStatus.failure || failure == null) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failure.message(context.l10n)),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AuthHeader(onBack: () => context.pop()),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s16,
                children: [
                  Text(copy.authForgotTitle, style: AppText.h2),
                  AppField(
                    label: copy.authEmail,
                    required: true,
                    child: AppTextField(
                      controller: _email,
                      hint: copy.authEmail,
                      keyboardType: TextInputType.emailAddress,
                      ltr: true,
                    ),
                  ),
                  if (_sent)
                    AppAlert(
                      info: true,
                      icon: AppIcons.mail,
                      text: copy.authResetSent,
                    )
                  else
                    BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
                      listener: _onStateChanged,
                      builder: (context, state) => AppButton(
                        copy.authSend,
                        onPressed: _send,
                        disabled: state.isSubmitting,
                      ),
                    ),
                  AuthSwitchLine(
                    action: copy.authLogin,
                    onTap: () => context.go(AppRoutes.login),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
