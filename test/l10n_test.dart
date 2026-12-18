import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final ar = _arb('app_ar.arb');
  final en = _arb('app_en.arb');

  test('every English key exists in the Arabic template', () {
    expect(_keys(en).difference(_keys(ar)), isEmpty);
  });

  test('English messages use the same placeholders as Arabic', () {
    final holder = RegExp(r'\{([a-zA-Z]\w*)');
    for (final k in _keys(en)) {
      expect(
        holder.allMatches(en[k] as String).map((m) => m[1]).toSet(),
        holder.allMatches(ar[k] as String).map((m) => m[1]).toSet(),
        reason: k,
      );
    }
  });

  test('every Arabic key has an English translation', () {
    expect(_keys(ar).difference(_keys(en)), isEmpty);
  });
}
