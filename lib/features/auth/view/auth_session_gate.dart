import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/auth_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../cubit/auth_session_cubit.dart';

class AuthSessionGate extends StatelessWidget {
  const AuthSessionGate({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = AuthLocalizations.of(context);
    return BlocBuilder<AuthSessionCubit, AuthSessionState>(
      builder: (context, state) {
        if (state.status == AuthSessionStatus.authenticated) {
          return const _SessionRedirect(AppRoutes.home);
        }
        if (state.status == AuthSessionStatus.unauthenticated) {
          return const _SessionRedirect(AppRoutes.login);
        }
        if (state.status == AuthSessionStatus.failed) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      copy.sessionUnavailable,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: AppColors.ink),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppButton(
                      copy.retry,
                      onPressed: context
                          .read<AuthSessionCubit>()
                          .restoreSession,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s16),
                Text(copy.sessionLoading),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SessionRedirect extends StatefulWidget {
  const _SessionRedirect(this.location);

  final String location;

  @override
  State<_SessionRedirect> createState() => _SessionRedirectState();
}

class _SessionRedirectState extends State<_SessionRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(widget.location);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );
}
