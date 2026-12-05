import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock/mock_data.dart';
import '../../data/models/booking.dart';
import '../../data/models/patient.dart';
import '../../dev/demo_nav.dart';
import '../../features/auth/view/enable_notifications_screen.dart';
import '../../features/auth/view/forgot_password_screen.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/otp_screen.dart';
import '../../features/auth/view/signup_screen.dart';
import '../../features/booking/view/booking_screen.dart';
import '../../features/booking/view/booking_summary_screen.dart';
import '../../features/booking/view/doctor_screen.dart';
import '../../features/booking/view/doctors_screen.dart';
import '../../features/clinic/view/clinic_screen.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/offers/view/offers_screen.dart';
import '../widgets/app_tab_bar.dart';
import 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Real screens built so far. Routes not listed here still show the
/// placeholder for their demo screen (lib/dev/).
final _screens = <String, GoRouterWidgetBuilder>{
  // A · Auth
  AppRoutes.login: (_, _) => const LoginScreen(),
  AppRoutes.signup: (_, _) => const SignupScreen(),
  AppRoutes.completeProfile: (_, s) => SignupScreen(
        provider: s.uri.queryParameters['provider'] ?? 'Apple',
        prefill: s.extra as UserProfile?,
      ),
  AppRoutes.otp: (_, s) => OtpScreen(
        phone: (s.extra as String?)?.trim().isNotEmpty == true
            ? s.extra! as String
            : MockData.user.phone,
      ),
  AppRoutes.enableNotifications: (_, _) => const EnableNotificationsScreen(),
  AppRoutes.forgotPassword: (_, _) => const ForgotPasswordScreen(),
  AppRoutes.forgotPasswordSent: (_, s) => ForgotPasswordScreen(
        sentTo: (s.extra as String?)?.trim().isNotEmpty == true
            ? s.extra! as String
            : MockData.user.email,
      ),

  // B · Home & offers
  AppRoutes.home: (_, _) => const HomeScreen(),
  AppRoutes.offers: (_, _) => const OffersScreen(),
  AppRoutes.clinicOffers: (_, s) => OffersScreen(
        clinicId: s.uri.queryParameters['id'] ?? MockData.clinic1.id,
        clinicName: s.uri.queryParameters['name'] ?? MockData.clinic1.name,
      ),

  // D · Clinic
  AppRoutes.clinic: (_, s) =>
      ClinicScreen(clinicId: s.uri.queryParameters['id'] ?? MockData.clinic1.id),

  // E · Booking
  AppRoutes.doctors: (_, s) => DoctorsScreen(
        department: s.uri.queryParameters['dept'] ?? MockData.doctor1.specialty,
      ),
  AppRoutes.doctor: (_, s) => DoctorScreen(
        doctorId: s.uri.queryParameters['id'] ?? MockData.doctor1.id,
        department: s.uri.queryParameters['dept'],
      ),
  AppRoutes.booking: (_, s) => BookingScreen(
        doctorId: s.uri.queryParameters['doctor'] ?? MockData.doctor1.id,
        department: s.uri.queryParameters['dept'] ?? MockData.doctor1.specialty,
      ),
  AppRoutes.bookingSummary: (_, s) =>
      BookingSummaryScreen(draft: s.extra as BookingDraft? ?? _fallbackDraft()),
  AppRoutes.bookingSuccess: (_, s) {
    final (draft, number) =
        s.extra as (BookingDraft, int)? ?? (_fallbackDraft(), 1248);
    return BookingSuccessScreen(draft: draft, number: number);
  },
};

/// Demo booking (E4/E5) when a screen is opened without a draft,
/// e.g. from a placeholder.
BookingDraft _fallbackDraft() => BookingDraft(
      doctor: MockData.doctor1,
      clinic: MockData.clinic1,
      department: MockData.doctor1.specialty,
      dateTime: MockData.upcoming[1].dateTime,
      patientName: MockData.user.displayName,
    );

Widget _screen(BuildContext context, GoRouterState state) =>
    _screens[state.uri.path]?.call(context, state) ??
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
