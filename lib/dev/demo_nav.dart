// TEMPORARY dev scaffolding: placeholder screens that follow the demo links
// exactly (docs/NAVIGATION.md). Each placeholder is replaced by the real
// screen during Phase 4; delete this folder when all screens are built.

import 'package:flutter/material.dart';

import '../core/router/app_router.dart';
import '../core/router/app_routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text.dart';
import 'demo_catalog.g.dart';

abstract final class DemoNav {
  /// Demo screen code -> app location.
  static const locations = <String, String>{
    'A2-Login': AppRoutes.login,
    'A3-Empty': AppRoutes.signup,
    'A4-Prefilled': AppRoutes.completeProfile,
    'A5-Waiting': AppRoutes.otp,
    'A6-Notifications': AppRoutes.enableNotifications,
    'A7-Email': AppRoutes.forgotPassword,
    'A7-Sent': AppRoutes.forgotPasswordSent,
    'B1-Home': AppRoutes.home,
    'B4-Offers': AppRoutes.offers,
    'B4-Offers-FromClinic': AppRoutes.clinicOffers,
    'C1-BeforeTyping': AppRoutes.search,
    'C1-AllTypes': AppRoutes.searchResults,
    'C2-Closed': AppRoutes.searchFilter,
    'C3-WithLocation': AppRoutes.map,
    'C3-PinSelected': '${AppRoutes.map}?v=pin',
    'D1-Clinic': AppRoutes.clinic,
    'E1-Doctors': AppRoutes.doctors,
    'E2-Doctor': AppRoutes.doctor,
    'E3-Day': AppRoutes.booking,
    'E3-Time': '${AppRoutes.booking}?v=time',
    'E3-Dependants': '${AppRoutes.booking}?v=dependants',
    'E4-Summary': AppRoutes.bookingSummary,
    'E4-Summary-Dependant': '${AppRoutes.bookingSummary}?v=dependant',
    'E5-Success': AppRoutes.bookingSuccess,
    'F2-Summary': AppRoutes.emergencySummary,
    'F3-GoToClinic': AppRoutes.emergencySuccess,
    'G1-Upcoming': AppRoutes.appointments,
    'G1-Completed': '${AppRoutes.appointments}?tab=completed',
    'G1-Cancelled': '${AppRoutes.appointments}?tab=cancelled',
    'G1-CancelToast': '${AppRoutes.appointments}?v=toast',
    'G3-Confirmed': AppRoutes.appointment,
    'G3-YouCancelled': '${AppRoutes.appointment}?v=cancelled',
    'G4-Notifications': AppRoutes.notifications,
    'G4-AllRead': '${AppRoutes.notifications}?v=read',
    'H1-Profile': AppRoutes.profile,
    'H2-EditProfile': AppRoutes.editProfile,
    'H3-Medical-Empty': AppRoutes.medical,
    'H4-Patients': AppRoutes.patients,
    'H5-AddPatient': AppRoutes.addPatient,
    'H5-AddPatient-Booking': '${AppRoutes.addPatient}?from=booking',
    'H5-AddPatient-Emergency': '${AppRoutes.addPatient}?from=emergency',
    'H6-PatientData': AppRoutes.patientData,
    'I1-Settings': AppRoutes.settings,
    'I2-ChangePassword': AppRoutes.changePassword,
    'I4-PendingDeletion': AppRoutes.pendingDeletion,
    'I5-About': AppRoutes.about,
    'I6-ContentPage': AppRoutes.content,
    // In-screen states reached by demo links (same route, `v` = variant).
    'B1-Filtered': '${AppRoutes.home}?v=filtered',
    'B4-Offers-Filtered': '${AppRoutes.offers}?v=filtered',
    'C1-Chips': '${AppRoutes.searchResults}?v=chips',
    'C2-Typing': '${AppRoutes.searchFilter}?v=typing',
    'C2-Insurance': '${AppRoutes.searchFilter}?v=insurance',
    'C2-Switches': '${AppRoutes.searchFilter}?v=switches',
    'H3-Medical-Filled': '${AppRoutes.medical}?v=filled',
    'H5-Files': '${AppRoutes.addPatient}?v=files',
    'I1-NotifOff': '${AppRoutes.settings}?v=off',
  };

  /// Shown as bottom sheets / dialogs over a host page (no route).
  static const sheetHosts = <String, String?>{
    'B2-SortMenu': AppRoutes.home,
    'B3-Filter-Empty': AppRoutes.home,
    'B3-Filter-InsOpen': AppRoutes.home,
    'B3-Filter-Selected': AppRoutes.home,
    'B5-OffersFilter': null, // offers or clinic offers
    'B5-OffersFilter-Open': null,
    'B6-OffersSort': null,
    'D2-Hours': AppRoutes.clinic,
    'D3-Address': AppRoutes.clinic,
    'D4-Insurance-Short': AppRoutes.clinic,
    'F1-Me': AppRoutes.clinic,
    'F1-Dependant': AppRoutes.clinic,
    'G2-CancelConfirm': AppRoutes.appointments,
    'I3-DeleteConfirm': null, // settings or about
    'H5-RelationOpen': null,
    'X2-ReportPicker': null,
    'X2-FilesPicker': null,
    'X3-Permission': null,
    'X3-Denied': null,
  };

  /// Targets that reset the stack (tab roots, auth root, end-of-flow screens).
  static const _resetTargets = {
    'A2-Login',
    'B1-Home',
    'G1-Upcoming',
    'G1-Completed',
    'G1-Cancelled',
    'G1-CancelToast',
    'H1-Profile',
    'E5-Success',
    'F3-GoToClinic',
    'I4-PendingDeletion',
  };

  static String codeFor(Uri uri) {
    final s = uri.toString();
    for (final e in locations.entries) {
      if (e.value == s) return e.key;
    }
    for (final e in locations.entries) {
      if (e.value == uri.path) return e.key;
    }
    return '?';
  }

  static bool _isBack(String label) => label == 'رجوع' || label == 'إغلاق';

  static void open(String from, DemoLink link) {
    final nav = rootNavigatorKey.currentState!;
    final target = link.target;

    if (sheetHosts.containsKey(from)) {
      nav.pop(); // close the sheet
      if (_isBack(link.label)) return; // demo "back" = page under the sheet
    } else if (_isBack(link.label) && !sheetHosts.containsKey(target)) {
      if (appRouter.canPop()) {
        appRouter.pop();
      } else {
        appRouter.go(locations[target]!);
      }
      return;
    }

    if (sheetHosts.containsKey(target)) {
      final host = sheetHosts[target];
      while (host != null &&
          appRouter.state.uri.path != host &&
          appRouter.canPop()) {
        appRouter.pop();
      }
      _showSheet(target);
      return;
    }

    final loc = locations[target]!;
    if (_resetTargets.contains(target)) {
      appRouter.go(loc);
    } else if (Uri.parse(loc).path == appRouter.state.uri.path) {
      appRouter.replace(loc); // same screen, different state
    } else {
      appRouter.push(loc);
    }
  }

  static void _showSheet(String code) {
    showModalBottomSheet<void>(
      context: rootNavigatorKey.currentContext!,
      isScrollControlled: true,
      builder: (_) => _PlaceholderBody(code: code, inSheet: true),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final tabs = demoCatalog[code]?.hasTabs ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(code), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s16,
          AppSpacing.s16,
          tabs ? AppSizes.tabBarH + AppSpacing.s16 * 3 : AppSpacing.s24,
        ),
        child: _PlaceholderBody(code: code),
      ),
    );
  }
}

class _PlaceholderBody extends StatelessWidget {
  const _PlaceholderBody({required this.code, this.inSheet = false});

  final String code;
  final bool inSheet;

  @override
  Widget build(BuildContext context) {
    final screen = demoCatalog[code];
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s10,
      children: [
        if (inSheet) Text(code, style: AppText.header),
        Text(screen?.title ?? code, style: AppText.h2),
        Text('شاشة مؤقتة · الأزرار حسب روابط الديمو', style: AppText.caption),
        const SizedBox(height: AppSpacing.s6),
        for (final l in screen?.links ?? const <DemoLink>[])
          OutlinedButton(
            onPressed: () => DemoNav.open(code, l),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.label,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyStrong.copyWith(color: AppColors.navy),
                  ),
                ),
                Text(l.target, style: AppText.caption),
              ],
            ),
          ),
      ],
    );
    return inSheet
        ? SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s24),
              child: body,
            ),
          )
        : body;
  }
}
