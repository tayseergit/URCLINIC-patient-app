import 'arabic_digits.dart';

/// Date/time text exactly as written in the demo, e.g.
/// "الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً". Every method takes the app language
/// ([lang], `ar` by default); English gives "Sunday 6 December 2026, 5:30 PM".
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
  static const _weekdaysEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static bool _ar(String lang) => lang != 'en';

  /// Numbers: Arabic-Indic in Arabic, Latin in English.
  static String _n(int n, String lang) => _ar(lang) ? n.arDigits : '$n';

  static String weekday(DateTime d, {String lang = 'ar'}) =>
      (_ar(lang) ? _weekdays : _weekdaysEn)[d.weekday - 1];
  static String month(DateTime d, {String lang = 'ar'}) =>
      (_ar(lang) ? _months : _monthsEn)[d.month - 1];

  /// "٦ ديسمبر"
  static String dayMonth(DateTime d, {String lang = 'ar'}) =>
      '${_n(d.day, lang)} ${month(d, lang: lang)}';

  /// "٢٢ يناير ١٩٩٤"
  static String date(DateTime d, {String lang = 'ar'}) =>
      '${dayMonth(d, lang: lang)} ${_n(d.year, lang)}';

  /// "الأحد ٦ ديسمبر"
  static String weekdayDayMonth(DateTime d, {String lang = 'ar'}) =>
      '${weekday(d, lang: lang)} ${dayMonth(d, lang: lang)}';

  /// "الأحد ٦ ديسمبر ٢٠٢٦"
  static String fullDate(DateTime d, {String lang = 'ar'}) =>
      '${weekday(d, lang: lang)} ${date(d, lang: lang)}';

  /// "٥:٣٠" (12-hour, no period)
  static String clock(DateTime d, {String lang = 'ar'}) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final text = '$h:${d.minute.toString().padLeft(2, '0')}';
    return _ar(lang) ? text.arDigits : text;
  }

  /// "صباحاً" / "مساءً" (AM / PM)
  static String period(DateTime d, {String lang = 'ar'}) => _ar(lang)
      ? (d.hour < 12 ? 'صباحاً' : 'مساءً')
      : (d.hour < 12 ? 'AM' : 'PM');

  /// "٥:٣٠ مساءً"
  static String time(DateTime d, {String lang = 'ar'}) =>
      '${clock(d, lang: lang)} ${period(d, lang: lang)}';

  /// "الأحد ٦ ديسمبر ٢٠٢٦، ٥:٣٠ مساءً"
  static String fullDateTime(DateTime d, {String lang = 'ar'}) =>
      '${fullDate(d, lang: lang)}${_ar(lang) ? '،' : ','} '
      '${time(d, lang: lang)}';
}
