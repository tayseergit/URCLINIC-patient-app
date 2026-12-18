import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/patient.dart';
import 'package:urclinic_patient_app/core/l10n/l10n.dart';
import 'package:urclinic_patient_app/core/utils/ar_date.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/booking.dart';
import 'package:urclinic_patient_app/data/models/clinic.dart';
import 'package:urclinic_patient_app/data/repositories/api_appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/emergency/cubit/emergency_cubit.dart';
import 'package:urclinic_patient_app/features/emergency/cubit/emergency_summary_cubit.dart';
import 'package:urclinic_patient_app/features/emergency/view/emergency_screens.dart';

import 'support/fake_api.dart';

EmergencyDraft _draft({bool dependant = false}) => EmergencyDraft(
  clinic: const Clinic(id: '7', name: 'عيادة'),
  patientName: 'مريم',
  dependant: dependant
      ? const Dependant(
          id: '9',
          firstName: 'a',
          secondName: 'b',
          lastName: 'c',
          relationship: Relationship.child,
        )
      : null,
);

EmergencySummaryCubit _cubit(FakeApi api, {bool dependant = false}) =>
    EmergencySummaryCubit(
      ApiAppointmentRepository(api.dio()),
      _draft(dependant: dependant),
    );

void main() {
  group('emergency API', () {
    test(
      '201: created, number from the server, no body without a patient',
      () async {
        final api = FakeApi({
          'POST /branches/7/emergency': const FakeReply({
            'id': 3057,
            'status': 'new',
          }, status: 201),
        });
        final c = _cubit(api);
        await c.confirm();
        expect(c.state.status, EmergencySummaryStatus.success);
        expect(c.state.receipt!.number, 3057);
        expect(c.state.receipt!.alreadyRequested, isFalse);
        expect(api.to('POST /branches/7/emergency').single.data, isEmpty);
      },
    );

    test('for a dependant it sends dependantId', () async {
      final api = FakeApi({
        'POST /branches/7/emergency': const FakeReply({
          'id': 1,
          'status': 'new',
        }, status: 201),
      });
      await _cubit(api, dependant: true).confirm();
      expect(api.to('POST /branches/7/emergency').single.data, {
        'dependantId': 9,
      });
    });

    test('200: the already open request is a success, flagged', () async {
      final api = FakeApi({
        'POST /branches/7/emergency': const FakeReply({
          'id': 3000,
          'status': 'new',
        }),
      });
      final c = _cubit(api);
      await c.confirm();
      expect(c.state.status, EmergencySummaryStatus.success);
      expect(c.state.receipt!.alreadyRequested, isTrue);
      expect(c.state.receipt!.number, 3000);
    });

    test('409: emergency is off, nothing is created', () async {
      final api = FakeApi({
        'POST /branches/7/emergency': const FakeReply({
          'message': 'emergency_unavailable',
        }, status: 409),
      });
      final c = _cubit(api);
      await c.confirm();
      expect(c.state.status, EmergencySummaryStatus.failure);
      expect(c.state.unavailable, isTrue);
      expect(c.state.receipt, isNull);
    });

    test('another error is a failure that can be retried', () async {
      final api = FakeApi({
        'POST /branches/7/emergency': const FakeReply({
          'message': 'oops',
        }, status: 500),
      });
      final c = _cubit(api);
      await c.confirm();
      expect(c.state.status, EmergencySummaryStatus.failure);
      expect(c.state.unavailable, isFalse);

      api.routes['POST /branches/7/emergency'] = const FakeReply({
        'id': 5,
        'status': 'new',
      }, status: 201);
      await c.confirm();
      expect(c.state.status, EmergencySummaryStatus.success);
    });
  });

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
    expect(c.state.dependants.map((d) => d.relationship), [
      Relationship.child,
      Relationship.parent,
    ]);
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
    final a = await MockAppointmentRepository().bookEmergency(clinicId: 'c1');
    expect(a.number, 3057);
    expect(
      ArDate.fullDateTime(a.createdAt),
      'الجمعة ٤ ديسمبر ٢٠٢٦، ٨:١٥ مساءً',
    );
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
