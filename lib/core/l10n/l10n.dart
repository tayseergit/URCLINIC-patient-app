import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../utils/arabic_digits.dart';

export '../../l10n/app_localizations.dart';

extension AppL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Current app language code: `ar` or `en`.
  String get languageCode => Localizations.localeOf(this).languageCode;

  bool get isArabic => languageCode == 'ar';

  /// Numbers inside sentences: Arabic-Indic digits in Arabic, Latin otherwise.
  String digits(int n) => isArabic ? n.arDigits : '$n';

  /// Joins list items with the language's separator ("، " or ", ").
  String joinList(Iterable<String> items) => items.join(isArabic ? '، ' : ', ');

  /// "٣/٢٥٠" kept in reading order inside RTL text.
  String slashCounter(int n, int max) {
    final rlm = String.fromCharCode(0x200F);
    return '${digits(n)}$rlm/$rlm${digits(max)}';
  }

  /// "٢ / ٥" (gallery position).
  String pageCounter(int i, int n) => '${digits(i)} / ${digits(n)}';
}
