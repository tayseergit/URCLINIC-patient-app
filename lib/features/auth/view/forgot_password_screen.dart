import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../domain/repositories/auth_repository.dart';
import '../cubit/forgot_password_cubit.dart';
import '../widgets/auth_widgets.dart';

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

  Future<void> _send() async {
    await context.read<ForgotPasswordCubit>().send(_email.text);
    if (mounted) {
      context.push(AppRoutes.forgotPasswordSent, extra: _email.text);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  Text(AuthStrings.forgotTitle, style: AppText.h2),
                  AppField(
                    label: AppStrings.email,
                    required: true,
                    child: AppTextField(
                      controller: _email,
                      hint: AppStrings.email,
                      keyboardType: TextInputType.emailAddress,
                      ltr: true,
                    ),
                  ),
                  if (_sent)
                    const AppAlert(
                      info: true,
                      icon: AppIcons.mail,
                      text: AuthStrings.resetSent,
                    )
                  else
                    AppButton(AuthStrings.send, onPressed: _send),
                  AuthSwitchLine(
                    action: AuthStrings.login,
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
