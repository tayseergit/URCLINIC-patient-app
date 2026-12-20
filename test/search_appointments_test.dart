import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/appointment.dart';
import 'package:urclinic_patient_app/data/models/home_feed.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/notification_repository.dart';
import 'package:urclinic_patient_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:urclinic_patient_app/features/appointments/cubit/appointments_cubit.dart';
import 'package:urclinic_patient_app/features/search/cubit/search_cubit.dart';

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('C · search', () {
    test('C1-BeforeTyping → typing gives the 6 demo results', () async {
      final c = SearchCubit(MockClinicRepository());
      await settle();
      expect(c.state.isIdle, isTrue);
      expect(c.state.results, isEmpty);
      await c.setQuery('أسنان');
      expect(c.state.results.length, 6);
      expect(c.state.results.map((r) => r.type).toSet().length, 4);
    });

    test('C2 → C1-Chips: filter (٣) gives 2 doctors; removing chips', () async {
      final c = SearchCubit(MockClinicRepository());
      await settle();
      const f = SearchFilter(
        specialties: {'تقويم الأسنان'},
        insurers: {'شركة تأمين تجريبية ١'},
        gender: DoctorGender.female,
      );
      expect(c.countFor(const SearchFilter()), 6);
      expect(c.countFor(f), 2);
      await c.applyFilter(f);
      expect(c.state.filter.count, 3);
      expect(c.chips, const [
        SearchChip(SearchChipKind.specialty, 'تقويم الأسنان'),
        SearchChip(SearchChipKind.insurer, 'شركة تأمين تجريبية ١'),
        SearchChip(SearchChipKind.gender, 'female'),
      ]);
      expect(c.state.results.map((r) => r.title), [
        'د. طبيبة تجريبية ٢',
        'د. طبيبة تجريبية ٤',
      ]);
      await c.removeChip(const SearchChip(SearchChipKind.gender, 'female'));
      expect(c.state.filter.gender, isNull);
      await c.removeChip(
        const SearchChip(SearchChipKind.specialty, 'تقويم الأسنان'),
      );
      await c.removeChip(
        const SearchChip(SearchChipKind.insurer, 'شركة تأمين تجريبية ١'),
      );
      expect(c.state.isIdle, isTrue);
    });

    test('C2 option lists', () async {
      final o = await MockClinicRepository().searchFilterOptions();
      expect(o.insurers.length, 5);
      expect(o.specialties.where((s) => s.contains('تقو')), ['تقويم الأسنان']);
    });
  });

  group('G · appointments & notifications', () {
    test('G1 tabs: 3 upcoming, 5 completed, 3 cancelled', () async {
      final repo = MockAppointmentRepository();
      expect((await repo.list(AppointmentsTab.upcoming)).length, 3);
      expect((await repo.list(AppointmentsTab.completed)).length, 5);
      expect((await repo.list(AppointmentsTab.cancelled)).length, 3);
    });

    test('G2 → G1-CancelToast: #1248 leaves "القادمة"', () async {
      final c = AppointmentsCubit(MockAppointmentRepository());
      await settle();
      await c.cancel(1248);
      expect(c.state.items.map((a) => a.number), [3057, 1252]);
      await c.selectTab(AppointmentsTab.cancelled);
      expect(c.state.items.first.number, 1248);
      expect(c.state.items.first.cancelledBy, CancelledBy.you);
    });

    test('G4: 2 unread, mark seen, "اقرأ الكل", demo links', () async {
      final repo = MockNotificationRepository();
      final items = (await repo.list()).items;
      expect(items.length, 7);
      expect(items.where((n) => !n.read).length, 2);
      expect(items.first.deepLink, isNull);
      expect(items[1].deepLink, '/appointment?number=1248');
      expect(items[4].deepLink, '/home');
      expect(items[5].deepLink, '/appointment?number=1215');
      await repo.markSeen(items.first.id);
      expect((await repo.list()).items.where((n) => !n.read).length, 1);
      await repo.markAllSeen([items[1].id]);
      expect((await repo.list()).items.every((n) => n.read), isTrue);
    });

    test('G4 cubit: loads, marks seen and all read', () async {
      final c = NotificationsCubit(MockNotificationRepository());
      await settle();
      expect(c.state.status, NotificationsStatus.ready);
      expect(c.state.hasUnread, isTrue);
      await c.markSeen(1);
      expect(c.state.items.first.read, isTrue);
      await c.markAllRead();
      expect(c.state.hasUnread, isFalse);
    });
  });
}
