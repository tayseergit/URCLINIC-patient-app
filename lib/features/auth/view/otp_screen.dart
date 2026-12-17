import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../domain/entities/verification_challenge.dart';
import '../domain/repositories/auth_repository.dart';
import '../cubit/otp_cubit.dart';
import '../widgets/auth_widgets.dart';

/// A5-Waiting
class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, required this.phone, required this.challenge});

  /// Number the code was sent to; only its last two digits are shown.
  final String phone;
  final VerificationChallenge challenge;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => OtpCubit(
        c.read<AuthRepository>(),
        challenge: challenge,
      ),
      child: _OtpView(phone: phone),
    );
  }
}

class _OtpView extends StatelessWidget {
  const _OtpView({required this.phone});

  final String phone;

  String get _lastTwo {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length < 2 ? digits : digits.substring(digits.length - 2);
  }

  String _countdown(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}'.arDigits;

  Future<void> _onCode(BuildContext context, String code) async {
    final done = await context.read<OtpCubit>().setCode(code);
    if (done && context.mounted) context.push(AppRoutes.enableNotifications);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              const AppHeader(title: AuthStrings.otpTitle),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s24,
                ),
                child: Column(
                  spacing: AppSpacing.s12,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.blueSoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        AppIcons.phone,
                        color: AppColors.blue,
                      ),
                    ),
                    Text(
                      AuthStrings.otpHeading,
                      style: AppText.h2,
                      textAlign: TextAlign.center,
                    ),
                    Text.rich(
                      TextSpan(
                        text: AuthStrings.otpSentTo,
                        children: [
                          TextSpan(text: ltrIsolate('••${_lastTwo.arDigits}')),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(
                        fontSize: 13.5,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    OtpInput(
                      length: OtpCubit.length,
                      onChanged: (code) => _onCode(context, code),
                    ),
                    BlocSelector<OtpCubit, OtpState, int>(
                      selector: (s) => s.secondsLeft,
                      builder: (context, s) => Text(
                        AuthStrings.resendIn + ltrIsolate(_countdown(s)),
                        textAlign: TextAlign.center,
                        style: AppText.caption.copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              BlocSelector<OtpCubit, OtpState, bool>(
                selector: (s) => s.code.length == OtpCubit.length,
                builder: (context, complete) => AppButton(
                  AuthStrings.confirm,
                  disabled: !complete,
                  onPressed: () => context.push(AppRoutes.enableNotifications),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
