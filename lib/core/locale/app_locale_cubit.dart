import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/locale_storage.dart';

class AppLocaleCubit extends Cubit<Locale> {
  AppLocaleCubit(this._storage) : super(const Locale('ar'));

  final LocaleStorage _storage;

  Future<void> load() async {
    try {
      final storedCode = await _storage.read();
      final languageCode = storedCode == 'en' ? 'en' : 'ar';
      if (!isClosed) emit(Locale(languageCode));
    } catch (_) {
      if (!isClosed) emit(const Locale('ar'));
    }
  }

  /// The account language came from the server: apply it, nothing to send.
  Future<void> applyServerLocale(String languageCode) async {
    if (languageCode == state.languageCode) return;
    await setLanguage(languageCode);
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') return;
    try {
      await _storage.write(languageCode);
    } catch (_) {
      // Keep the selected language for this run if storage is unavailable.
    }
    if (!isClosed) emit(Locale(languageCode));
  }
}
