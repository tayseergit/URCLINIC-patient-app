import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../dev/demo_nav.dart';
import '../widgets/app_tab_bar.dart';
import 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Builds the screen for a route. Each route currently shows the placeholder
/// for its demo screen. Replace with the real screen as each module is built.
Widget _screen(BuildContext context, GoRouterState state) =>
    PlaceholderScreen(code: DemoNav.codeFor(state.uri));

GoRoute _route(String path) => GoRoute(
      path: path,
      parentNavigatorKey: rootNavigatorKey,
      builder: _screen,
    );

GoRoute _tabRoute(String path) => GoRoute(path: path, builder: _screen);

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.login, // demo "start": A2-Login
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _TabShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          _tabRoute(AppRoutes.home),
          // Search screens show the tab bar in the demo (C1, C2).
          _tabRoute(AppRoutes.search),
          _tabRoute(AppRoutes.searchResults),
          _tabRoute(AppRoutes.searchFilter),
        ]),
        StatefulShellBranch(routes: [_tabRoute(AppRoutes.appointments)]),
        StatefulShellBranch(routes: [_tabRoute(AppRoutes.profile)]),
      ],
    ),
    for (final p in const [
      AppRoutes.login,
      AppRoutes.signup,
      AppRoutes.completeProfile,
      AppRoutes.otp,
      AppRoutes.enableNotifications,
      AppRoutes.forgotPassword,
      AppRoutes.forgotPasswordSent,
      AppRoutes.offers,
      AppRoutes.clinicOffers,
      AppRoutes.map,
      AppRoutes.clinic,
      AppRoutes.doctors,
      AppRoutes.doctor,
      AppRoutes.booking,
      AppRoutes.bookingSummary,
      AppRoutes.bookingSuccess,
      AppRoutes.emergencySummary,
      AppRoutes.emergencySuccess,
      AppRoutes.notifications,
      AppRoutes.appointment,
      AppRoutes.editProfile,
      AppRoutes.medical,
      AppRoutes.patients,
      AppRoutes.addPatient,
      AppRoutes.patientData,
      AppRoutes.settings,
      AppRoutes.changePassword,
      AppRoutes.pendingDeletion,
      AppRoutes.about,
      AppRoutes.content,
    ])
      _route(p),
  ],
);

class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: AppTabBar(
        index: shell.currentIndex,
        // Demo tab links always open the tab's first screen.
        onTap: (i) => shell.goBranch(i, initialLocation: true),
      ),
    );
  }
}
