import 'arabic_digits.dart';

/// Arabic date/time text exactly as written in the demo, e.g.
/// "الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً".
abstract final class ArDate {
  static const _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String weekday(DateTime d) => _weekdays[d.weekday - 1];
  static String month(DateTime d) => _months[d.month - 1];

  /// "٦ ديسمبر"
  static String dayMonth(DateTime d) => '${d.day.arDigits} ${month(d)}';

  /// "٢٢ يناير ١٩٩٤"
  static String date(DateTime d) => '${dayMonth(d)} ${d.year.arDigits}';

  /// "الأحد ٦ ديسمبر"
  static String weekdayDayMonth(DateTime d) => '${weekday(d)} ${dayMonth(d)}';

  /// "الأحد ٦ ديسمبر ٢٠٢٦"
  static String fullDate(DateTime d) => '${weekday(d)} ${date(d)}';

  /// "٥:٣٠" (12-hour, no period)
  static String clock(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$h:${d.minute.toString().padLeft(2, '0')}'.arDigits;
  }

  /// "صباحاً" / "مساءً"
  static String period(DateTime d) => d.hour < 12 ? 'صباحاً' : 'مساءً';

  /// "٥:٣٠ مساءً"
  static String time(DateTime d) => '${clock(d)} ${period(d)}';

  /// "الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً"
  static String fullDateTime(DateTime d) => '${fullDate(d)}، ${time(d)}';
}
