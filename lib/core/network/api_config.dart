class ApiConfig {
  /// Override: flutter run --dart-define=API_URL=http://.../v1
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://clinics.findosystem.com/v1',
  );
}
