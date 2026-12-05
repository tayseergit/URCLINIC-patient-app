const _western = '0123456789';
const _eastern = '٠١٢٣٤٥٦٧٨٩';

extension ArabicDigits on String {
  /// "12:30" -> "١٢:٣٠". The demo shows Arabic-Indic digits in Arabic UI.
  /// Do not use on phone numbers or emails (they stay LTR / western).
  String get arDigits {
    final b = StringBuffer();
    for (final ch in split('')) {
      final i = _western.indexOf(ch);
      b.write(i < 0 ? ch : _eastern[i]);
    }
    return b.toString();
  }
}

extension ArabicDigitsInt on int {
  String get arDigits => toString().arDigits;
}
