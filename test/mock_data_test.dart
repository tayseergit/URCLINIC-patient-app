import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/ar_date.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';

/// Formatted mock data must read exactly like the demo text.
void main() {
  test('appointment date/time matches G1', () {
    expect(
      ArDate.fullDateTime(MockData.upcoming[1].dateTime),
      'الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً',
    );
    expect(
      ArDate.fullDateTime(MockData.upcoming[2].dateTime),
      'الثلاثاء ٨ ديسمبر ٢٠٢٦، ١٠:٣٠ صباحاً',
    );
    expect(
      ArDate.fullDateTime(MockData.completed.last.dateTime),
      'السبت ٣١ أكتوبر ٢٠٢٦، ٢:٠٥ صباحاً',
    );
  });

  test('offers and profile dates match the demo', () {
    expect(ArDate.dayMonth(MockData.homeOffers.first.endDate), '١٠ ديسمبر');
    expect(ArDate.date(MockData.user.birthDate), '٢٢ يناير ١٩٩٤');
    expect(
      ArDate.weekdayDayMonth(MockData.bookingSelectedDay),
      'الأحد ٦ ديسمبر',
    );
    expect(ArDate.clock(MockData.eveningSlots[3].time), '٥:٣٠');
  });

  test('labels', () {
    expect(MockData.clinic1.label, 'عيادة تجريبية ١ – فرع السالمية');
    expect(MockData.user.displayName, 'مريم تجريبي');
    expect(MockData.dependants.first.displayName, 'مريض تابع تجريبي ١');
  });
}
