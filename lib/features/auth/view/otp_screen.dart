import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/strings/auth_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../cubit/auth_session_cubit.dart';
import '../cubit/otp_cubit.dart';
import '../domain/entities/verification_challenge.dart';
import '../domain/repositories/auth_repository.dart';
import '../widgets/auth_widgets.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, required this.phone, required this.challenge});

  final String phone;
  final VerificationChallenge challenge;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OtpCubit(
        context.read<AuthRepository>(),
        challenge: challenge,
      ),
      child: _OtpView(phone: phone),
    );
  }
}

class _OtpView extends StatelessWidget {
  const _OtpView({required this.phone});

  final String phone;

  String get _phoneLastTwo {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length < 2 ? digits : digits.substring(digits.length - 2);
  }

  String _countdown(int seconds, AuthLocalizations copy) {
    final time = '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return copy.isEnglish ? time : time.arDigits;
  }

  @override
  Widget build(BuildContext context) {
    final copy = AuthLocalizations.of(context);
    return BlocConsumer<OtpCubit, OtpState>(
      listener: (context, state) {
        if (state.status == OtpStatus.success && state.account != null) {
          context.read<AuthSessionCubit>().authenticate(state.account!);
          context.go(AppRoutes.home);
        } else if (state.status == OtpStatus.failure && state.failure != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  context.read<AppLocaleCubit>().text(
                    state.failure!.localizationKey,
                  ),
                ),
              ),
            );
        }
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s16,
              children: [
                AppHeader(title: copy.otpTitle),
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
                        copy.otpHeading,
                        style: AppText.h2,
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        copy.codeSentTo(
                          state.challenge.channel,
                          copy.isEnglish
                              ? _phoneLastTwo
                              : _phoneLastTwo.arDigits,
                        ),
                        textAlign: TextAlign.center,
                        style: AppText.body.copyWith(
                          fontSize: 13.5,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      OtpInput(
                        length: OtpCubit.length,
                        onChanged: context.read<OtpCubit>().setCode,
                      ),
                      if (state.secondsLeft > 0)
                        Text(
                          copy.resendCountdown(
                            _countdown(state.secondsLeft, copy),
                          ),
                          textAlign: TextAlign.center,
                          style: AppText.caption.copyWith(fontSize: 13),
                        )
                      else
                        TextButton(
                          onPressed: state.isSubmitting
                              ? null
                              : context.read<OtpCubit>().resend,
                          child: Text(copy.resendCode),
                        ),
                    ],
                  ),
                ),
                AppButton(
                  state.isSubmitting ? copy.verifying : copy.verify,
                  disabled: state.isSubmitting ||
                      state.code.length != OtpCubit.length,
                  onPressed: context.read<OtpCubit>().verify,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
