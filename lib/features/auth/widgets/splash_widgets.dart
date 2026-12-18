import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../cubit/auth_session_cubit.dart';

/// White screen with the blue "URCLINIC" word in the middle.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.card,
      body: Center(
        child: Text(
          context.l10n.commonAppName,
          textDirection: TextDirection.ltr,
          style: AppText.title.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.blue,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// The session could not be checked (no connection): message + retry.
class SplashFailed extends StatelessWidget {
  const SplashFailed({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.card,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.authSessionUnavailable,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppButton(
                context.l10n.authRetry,
                onPressed: context.read<AuthSessionCubit>().restoreSession,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps the splash on screen for one frame, then goes to [location].
class SplashRedirect extends StatefulWidget {
  const SplashRedirect(this.location, {super.key});

  final String location;

  @override
  State<SplashRedirect> createState() => _SplashRedirectState();
}

class _SplashRedirectState extends State<SplashRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(widget.location);
    });
  }

  @override
  Widget build(BuildContext context) => const SplashLogo();
}
