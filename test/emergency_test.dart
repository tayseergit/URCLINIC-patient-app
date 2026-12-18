import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/l10n/l10n.dart';
import 'package:urclinic_patient_app/core/utils/ar_date.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/booking.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/emergency/cubit/emergency_cubit.dart';
import 'package:urclinic_patient_app/features/emergency/view/emergency_screens.dart';

void main() {
  Future<EmergencyCubit> loaded() async {
    final c = EmergencyCubit(MockProfileRepository());
    for (var i = 0; i < 10 && c.state.dependants.isEmpty; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return c;
  }

  test('F1-Me: "أنا" selected by default, two dependants listed', () async {
    final c = await loaded();
    expect(c.state.dependant, isNull);
    expect(c.state.dependants.map((d) => d.relation), ['أبناء', 'أم']);
    expect(c.draft(MockData.clinic1).patientName, 'مريم تجريبي');
  });

  test('F1-Dependant → back to أنا', () async {
    final c = await loaded();
    c.selectDependant(c.state.dependants.first);
    expect(
      c.draft(MockData.clinic1).dependant?.displayName,
      'مريض تابع تجريبي ١',
    );
    c.selectMe();
    expect(c.state.dependant, isNull);
  });

  test('F3: emergency booking is #3057 at the demo time', () async {
    final a = await MockAppointmentRepository().bookEmergency();
    expect(a.number, 3057);
    expect(ArDate.fullDateTime(a.dateTime), 'الجمعة ٤ ديسمبر ٢٠٢٦، ٨:١٥ مساءً');
  });

  testWidgets('F2-Summary shows the demo rows', (tester) async {
    final draft = EmergencyDraft(
      clinic: MockData.clinic1,
      patientName: MockData.user.displayName,
    );
    await tester.pumpWidget(
      RepositoryProvider<AppointmentRepository>(
        create: (_) => MockAppointmentRepository(),
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: EmergencySummaryScreen(draft: draft),
          ),
        ),
      ),
    );
    for (final t in [
      'ملخص حجز الطوارئ',
      'طوارئ ٢٤/٧',
      'الحين',
      'عيادة تجريبية ١ – فرع السالمية',
      'السالمية',
      'مريم تجريبي',
      'تأكيد الحجز',
      'رجوع',
    ]) {
      expect(find.text(t), findsWidgets, reason: t);
    }
  });
}
