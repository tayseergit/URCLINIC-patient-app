import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_routes.dart';
import '../../home/cubit/home_cubit.dart';
import '../../profile/cubit/profile_cubits.dart';
import '../cubit/auth_session_cubit.dart';
import '../widgets/splash_widgets.dart';

/// App start: checks the session, and for a signed-in account waits for the
/// profile and the home (both start loading at sign-in) before opening Home.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthSessionCubit, AuthSessionState>(
      builder: (context, state) => switch (state.status) {
        AuthSessionStatus.checking => const SplashLogo(),
        AuthSessionStatus.unauthenticated => const SplashRedirect(
          AppRoutes.login,
        ),
        AuthSessionStatus.failed => const SplashFailed(),
        AuthSessionStatus.authenticated => const _WaitForData(),
      },
    );
  }
}

class _WaitForData extends StatelessWidget {
  const _WaitForData();

  @override
  Widget build(BuildContext context) {
    final loading =
        context.select(
          (ProfileCubit c) => c.state.status == ProfileStatus.loading,
        ) ||
        context.select((HomeCubit c) => c.state.status == HomeStatus.loading);
    // A failed load still opens Home: each screen shows its own retry.
    return loading ? const SplashLogo() : const SplashRedirect(AppRoutes.home);
  }
}
