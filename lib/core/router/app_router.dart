import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/features/auth/view/login_screen.dart';

import '../../data/mock/mock_data.dart';
import '../../data/models/appointment.dart';
import '../../data/models/booking.dart';
import '../../data/models/home_feed.dart';
import '../../features/appointments/view/appointment_details_screen.dart';
import '../../features/appointments/view/appointments_screen.dart';
import '../../features/auth/view/enable_notifications_screen.dart';
import '../../features/auth/view/forgot_password_screen.dart';
import '../../features/auth/view/splash_screen.dart';
import '../../features/auth/view/otp_screen.dart';
import '../../features/auth/view/otp_route_args.dart';
import '../../features/auth/view/signup_screen.dart';
import '../../features/booking/view/booking_screen.dart';
import '../../features/booking/view/booking_summary_screen.dart';
import '../../features/booking/view/doctor_screen.dart';
import '../../features/booking/view/doctors_screen.dart';
import '../../features/clinic/view/clinic_screen.dart';
import '../../features/emergency/view/emergency_screens.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/map/view/map_screen.dart';
import '../../features/notifications/view/notifications_screen.dart';
import '../../features/offers/view/offers_screen.dart';
import '../../features/patients/view/patient_form_screen.dart';
import '../../features/patients/view/patients_screen.dart';
import '../../features/profile/view/edit_profile_screen.dart';
import '../../features/profile/view/medical_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/search/view/search_screen.dart';
import '../../features/settings/view/change_password_screen.dart';
import '../../features/settings/view/settings_screens.dart';
import '../widgets/app_tab_bar.dart';
import 'app_routes.dart';
import '../l10n/l10n.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Screen for each route.
final _screens = <String, GoRouterWidgetBuilder>{
  // A · Auth
  AppRoutes.authGate: (_, _) => const SplashScreen(),
  AppRoutes.login: (_, _) => const LoginScreen(),
  AppRoutes.signup: (_, _) => const SignupScreen(),
  AppRoutes.otp: (_, s) {
    final args = s.extra as OtpRouteArgs;
    return OtpScreen(phone: args.phone, challenge: args.challenge);
  },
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

  // C · Search & map
  AppRoutes.search: (_, _) => const SearchScreen(),
  // Opened directly (placeholder links): demo query "أسنان", or the
  // C1-Chips filter.
  AppRoutes.searchResults: (_, s) => s.uri.queryParameters['v'] == 'chips'
      ? const SearchScreen(filter: _chipsFilter)
      : const SearchScreen(query: _demoQuery),
  AppRoutes.searchFilter: (_, _) =>
      const SearchScreen(query: _demoQuery, openFilter: true),
  AppRoutes.map: (_, s) =>
      MapScreen(selectFirst: s.uri.queryParameters['v'] == 'pin'),

  // D · Clinic
  AppRoutes.clinic: (_, s) => ClinicScreen(
    clinicId: s.uri.queryParameters['id'] ?? MockData.clinic1.id,
  ),

  // E · Booking
  AppRoutes.doctors: (_, s) => DoctorsScreen(
    clinicId: s.uri.queryParameters['clinic'] ?? MockData.clinic1.id,
    departmentId: _deptId(s),
    department: s.uri.queryParameters['dept'] ?? MockData.doctor1.specialty,
  ),
  AppRoutes.doctor: (_, s) => DoctorScreen(
    clinicId: s.uri.queryParameters['clinic'] ?? MockData.clinic1.id,
    departmentId: _deptId(s),
    doctorId: s.uri.queryParameters['id'] ?? MockData.doctor1.id,
    department: s.uri.queryParameters['dept'],
  ),
  AppRoutes.booking: (_, s) => BookingScreen(
    clinicId: s.uri.queryParameters['clinic'] ?? MockData.clinic1.id,
    departmentId: _deptId(s),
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

  // F · Emergency
  AppRoutes.emergencySummary: (_, s) => EmergencySummaryScreen(
    draft: s.extra as EmergencyDraft? ?? _fallbackEmergency(),
  ),
  AppRoutes.emergencySuccess: (_, s) {
    final (draft, receipt) =
        s.extra as (EmergencyDraft, EmergencyReceipt)? ??
        (_fallbackEmergency(), _fallbackReceipt());
    return EmergencySuccessScreen(draft: draft, receipt: receipt);
  },

  // G · Appointments & notifications
  AppRoutes.appointments: (_, s) => AppointmentsScreen(
    tab: switch (s.uri.queryParameters['tab']) {
      'completed' => AppointmentsTab.completed,
      'cancelled' => AppointmentsTab.cancelled,
      _ => AppointmentsTab.upcoming,
    },
  ),
  AppRoutes.notifications: (_, _) => const NotificationsScreen(),
  // G3: ?number=… (from notifications); placeholder links use ?v=cancelled.
  AppRoutes.appointment: (_, s) => AppointmentDetailsScreen(
    number:
        int.tryParse(s.uri.queryParameters['number'] ?? '') ??
        (s.uri.queryParameters['v'] == 'cancelled' ? 1215 : 1248),
  ),

  // H · Profile & patients
  AppRoutes.profile: (_, _) => const ProfileScreen(),
  AppRoutes.editProfile: (_, _) => const EditProfileScreen(),
  AppRoutes.medical: (_, s) =>
      MedicalScreen(filled: s.uri.queryParameters['v'] == 'filled'),
  AppRoutes.patients: (_, _) => const PatientsScreen(),
  // ?from=booking|emergency: same form; "حفظ"/back return to the opener.
  AppRoutes.addPatient: (_, _) => const PatientFormScreen(),
  AppRoutes.patientData: (_, s) => PatientFormScreen(
    dependantId: s.uri.queryParameters['id'] ?? MockData.dependants.first.id,
  ),

  // I · Settings & account
  AppRoutes.settings: (_, s) =>
      SettingsScreen(notificationsOn: s.uri.queryParameters['v'] != 'off'),
  AppRoutes.changePassword: (_, _) => const ChangePasswordScreen(),
  AppRoutes.pendingDeletion: (_, _) => const PendingDeletionScreen(),
  AppRoutes.about: (_, _) => const AboutScreen(),
  AppRoutes.content: (context, s) => ContentScreen(
    title: s.uri.queryParameters['title'] ?? context.l10n.commonPrivacy,
  ),
};

/// `deptId` of the doctors / doctor / booking routes; null when absent.
String? _deptId(GoRouterState s) {
  final id = s.uri.queryParameters['deptId'];
  return id == null || id.isEmpty ? null : id;
}

const _demoQuery = 'أسنان';
const _chipsFilter = SearchFilter(
  specialties: {'تقويم الأسنان'},
  insurers: {'شركة تأمين تجريبية ١'},
  gender: DoctorGender.female,
);

/// Demo emergency booking (F2/F3) for "أنا" at clinic 1.
EmergencyDraft _fallbackEmergency() => EmergencyDraft(
  clinic: MockData.clinic1,
  patientName: MockData.user.displayName,
);

/// Demo emergency request (#3057) when F3 is opened without one.
EmergencyReceipt _fallbackReceipt() => EmergencyReceipt(
  number: MockData.upcoming[0].number,
  createdAt: MockData.upcoming[0].dateTime,
);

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
    _screens[state.uri.path]!(context, state);

GoRoute _route(String path) =>
    GoRoute(path: path, parentNavigatorKey: rootNavigatorKey, builder: _screen);

GoRoute _tabRoute(String path) => GoRoute(path: path, builder: _screen);

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.authGate,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _TabShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            _tabRoute(AppRoutes.home),
            // Search screens show the tab bar in the demo (C1, C2).
            _tabRoute(AppRoutes.search),
            _tabRoute(AppRoutes.searchResults),
            _tabRoute(AppRoutes.searchFilter),
          ],
        ),
        StatefulShellBranch(routes: [_tabRoute(AppRoutes.appointments)]),
        StatefulShellBranch(routes: [_tabRoute(AppRoutes.profile)]),
      ],
    ),
    for (final p in const [
      AppRoutes.authGate,
      AppRoutes.login,
      AppRoutes.signup,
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
