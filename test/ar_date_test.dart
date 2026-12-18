import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/ar_date.dart';

void main() {
  final d = DateTime(2026, 12, 6, 17, 30);

  test('Arabic (default) matches the demo', () {
    expect(ArDate.fullDateTime(d), 'الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً');
  });

  test('English', () {
    expect(
      ArDate.fullDateTime(d, lang: 'en'),
      'Sunday 6 December 2026, 5:30 PM',
    );
    expect(ArDate.weekdayDayMonth(d, lang: 'en'), 'Sunday 6 December');
    expect(ArDate.clock(DateTime(2026, 1, 1, 0, 5), lang: 'en'), '12:05');
    expect(ArDate.period(DateTime(2026, 1, 1, 9), lang: 'en'), 'AM');
    expect(ArDate.date(DateTime(1994, 1, 22), lang: 'en'), '22 January 1994');
  });
}
