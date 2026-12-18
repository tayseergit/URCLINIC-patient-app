import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/ar_date.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_cubit.dart';

void main() {
  Future<BookingCubit> loaded() async {
    final c = BookingCubit(
      MockClinicRepository(),
      MockProfileRepository(),
      clinicId: 'c1',
      doctorId: 'd1',
      // The demo's "today": Sunday 6 December 2026.
      now: () => DateTime(2026, 12, 6),
    );
    for (var i = 0; i < 20 && c.state.slotsStatus != SlotsStatus.ready; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return c;
  }

  test('E3-Day: opens on الأحد ٦ ديسمبر, "التالي" disabled', () async {
    final c = await loaded();
    expect(ArDate.weekdayDayMonth(c.state.selectedDay!.date), 'الأحد ٦ ديسمبر');
    expect(c.state.periodSlots.length, 7); // morning: 7 slots, 2 booked
    expect(c.state.canContinue, isFalse);
  });

  test('E3-Time → E4: picking ٥:٣٠ مساءً builds the demo summary', () async {
    final c = await loaded();
    c.setPeriod(SlotPeriod.evening);
    final slot = c.state.periodSlots.firstWhere(
      (s) => ArDate.clock(s.time) == '٥:٣٠',
    );
    c.selectSlot(slot);
    expect(c.state.canContinue, isTrue);
    final d = c.draft(department: 'تقويم الأسنان');
    expect(ArDate.fullDate(d.dateTime), 'الأحد ٦ ديسمبر ٢٠٢٦');
    expect(ArDate.time(d.dateTime), '٥:٣٠ مساءً');
    expect(d.patientName, 'مريم تجريبي');
    expect(d.dependant, isNull);
  });

  test('booked slot cannot be selected; dependant defaults to first', () async {
    final c = await loaded();
    c.selectSlot(c.state.periodSlots.firstWhere((s) => s.booked));
    expect(c.state.selectedSlot, isNull);
    c.setForDependant(true);
    expect(c.state.selectedDependant?.displayName, 'مريض تابع تجريبي ١');
  });
}
