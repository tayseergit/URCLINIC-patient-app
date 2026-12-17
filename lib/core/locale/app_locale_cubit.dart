import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/locale_storage.dart';

class AppLocaleCubit extends Cubit<Locale> {
  AppLocaleCubit(this._storage) : super(const Locale('ar'));

  final LocaleStorage _storage;
  Map<String, String> _strings = const {};

  String text(String key) => _strings[key] ?? key;

  Future<void> _loadStrings(String languageCode) async {
    final raw = await rootBundle.loadString('assets/i18n/$languageCode.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _strings = decoded.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<void> load() async {
    try {
      final storedCode = await _storage.read();
      final languageCode = storedCode == 'en' ? 'en' : 'ar';
      await _loadStrings(languageCode);
      if (!isClosed) emit(Locale(languageCode));
    } catch (_) {
      try {
        await _loadStrings('ar');
      } catch (_) {
        _strings = const {};
      }
      if (!isClosed) emit(const Locale('ar'));
    }
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') return;
    try {
      await _loadStrings(languageCode);
    } catch (_) {
      return;
    }
    try {
      await _storage.write(languageCode);
    } catch (_) {
      // Keep the selected language for this run if storage is unavailable.
    }
    if (!isClosed) emit(Locale(languageCode));
  }
}
