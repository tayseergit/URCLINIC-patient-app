import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocaleStorage {
  static const _key = 'app_locale';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String languageCode) =>
      _storage.write(key: _key, value: languageCode);
}
