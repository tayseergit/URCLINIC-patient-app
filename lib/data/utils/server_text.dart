/// A server text sent in both languages (`{ar: …, en: …}`) in [lang].
/// Falls back to the other language when [lang] is empty, and to '' when the
/// value is missing.
String serverText(Object? value, String lang) {
  if (value is! Map) return '';
  final primary = value[lang];
  if (primary is String && primary.isNotEmpty) return primary;
  final other = value[lang == 'ar' ? 'en' : 'ar'];
  return other is String ? other : '';
}
