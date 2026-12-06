import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/repositories/auth_repository.dart';
import '../cubit/login_cubit.dart';
import '../widgets/auth_widgets.dart';

/// A2-Login
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => LoginCubit(c.read<AuthRepository>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    await context.read<LoginCubit>().login(
      email: _email.text,
      password: _password.text,
    );
    if (mounted) context.go(AppRoutes.home);
  }

  Future<void> _social(String provider) async {
    final profile = await context.read<LoginCubit>().socialLogin();
    if (mounted) {
      context.push(
        '${AppRoutes.completeProfile}?provider=$provider',
        extra: profile,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s24,
              ),
              child: Column(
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
                      ltr: true,
                    ),
                  ),
                  AppField(
                    label: AppStrings.password,
                    required: true,
                    child: AppPasswordField(
                      controller: _password,
                      hint: AppStrings.password,
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -AppSpacing.s6),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppLink(
                        AuthStrings.forgotPassword,
                        fontSize: 13.5,
                        onTap: () => context.push(AppRoutes.forgotPassword),
                      ),
                    ),
                  ),
                  Row(
                    spacing: AppSpacing.s10,
                    children: [
                      Expanded(
                        child: AppButton(AuthStrings.login, onPressed: _login),
                      ),
                      SocialButton.apple(onTap: () => _social('Apple')),
                      SocialButton.google(onTap: () => _social('Google')),
                    ],
                  ),
                  AuthSwitchLine(
                    prompt: AuthStrings.notMember,
                    action: AuthStrings.createAccount,
                    onTap: () => context.push(AppRoutes.signup),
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

/// "ليس عضواً؟ إنشاء حساب" / "هل لديك حساب؟ تسجيل الدخول".
class AuthSwitchLine extends StatelessWidget {
  const AuthSwitchLine({
    super.key,
    this.prompt,
    required this.action,
    required this.onTap,
  });

  final String? prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (prompt != null)
          Text(
            '$prompt ',
            style: AppText.body.copyWith(
              fontSize: 13.5,
              color: AppColors.inkSoft,
            ),
          ),
        AppLink(action, fontSize: 13.5, onTap: onTap),
      ],
    );
  }
}
