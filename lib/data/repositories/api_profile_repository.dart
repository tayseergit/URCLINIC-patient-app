import 'package:dio/dio.dart';

import '../models/patient.dart';
import 'profile_repository.dart';

/// Account holder and dependants from the API. Medical file, content pages
/// and account deletion are not connected yet and still come from the mock.
class ApiProfileRepository extends MockProfileRepository {
  ApiProfileRepository(this._dio);

  final Dio _dio;

  @override
  Future<UserProfile> profile() async {
    final r = await _dio.get<Map<String, dynamic>>('/me');
    return _profile(r.data ?? const <String, dynamic>{});
  }

  /// PUT /me with the same shape GET /me returns. When the server answers
  /// without a body, the sent values are what was saved.
  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final r = await _dio.put<Map<String, dynamic>>(
      '/me',
      data: {
        'name': {
          'first': profile.firstName,
          'middle': profile.secondName,
          'family': profile.lastName,
        },
        'email': profile.email,
        'phone': profile.phone.replaceAll(RegExp(r'\s'), ''),
        'birthDate': profile.birthDate.toIso8601String().substring(0, 10),
        'gender': profile.gender.name,
      },
    );
    final data = r.data;
    return data == null || data.isEmpty ? profile : _profile(data);
  }

  static UserProfile _profile(Map<String, dynamic> p) {
    final name = p['name'] as Map<String, dynamic>? ?? const {};
    return UserProfile(
      firstName: name['first'] as String? ?? '',
      secondName: name['middle'] as String? ?? '',
      lastName: name['family'] as String? ?? '',
      email: p['email'] as String? ?? '',
      phone: p['phone'] as String? ?? '',
      birthDate: _date(p['birthDate']) ?? DateTime(1970),
      gender: _gender(p['gender']) ?? Gender.female,
      locale: p['locale'] == 'en' ? 'en' : 'ar',
      notificationsOn: p['notificationsOn'] as bool? ?? true,
    );
  }

  /// PUT /me/preferences. Only the language is sent.
  @override
  Future<void> updateLocale(String code) async {
    await _dio.put<Map<String, dynamic>>(
      '/me/preferences',
      data: {'locale': code},
    );
  }

  /// PUT /me/preferences. Only the notifications switch is sent.
  @override
  Future<void> updateNotifications(bool on) async {
    await _dio.put<Map<String, dynamic>>(
      '/me/preferences',
      data: {'notificationsOn': on},
    );
  }

  @override
  Future<List<Dependant>> dependants() async {
    final r = await _dio.get<List<dynamic>>('/dependants');
    return [
      for (final d in r.data ?? const []) _dependant(d as Map<String, dynamic>),
    ];
  }

  /// There is no GET /dependants/{id}: the row comes from the list.
  @override
  Future<Dependant> dependant(String id) async =>
      (await dependants()).firstWhere((d) => d.id == id);

  @override
  Future<Dependant> addDependant(DependantInput input) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/dependants',
      data: _body(input),
    );
    return _dependant(r.data!);
  }

  @override
  Future<Dependant> updateDependant(String id, DependantInput input) async {
    final r = await _dio.put<Map<String, dynamic>>(
      '/dependants/$id',
      data: _body(input),
    );
    return _dependant(r.data!);
  }

  static Map<String, dynamic> _body(DependantInput i) => {
    'name': {
      'first': i.firstName,
      'middle': i.secondName,
      'family': i.lastName,
    },
    'gender': i.gender.name,
    'birthDate': i.birthDate.toIso8601String().substring(0, 10),
    'civilId': i.civilId,
    'relationship': i.relationship.name,
  };

  static Dependant _dependant(Map<String, dynamic> d) {
    final name = d['name'] as Map<String, dynamic>? ?? const {};
    return Dependant(
      id: '${d['id']}',
      firstName: name['first'] as String? ?? '',
      secondName: name['middle'] as String? ?? '',
      lastName: name['family'] as String? ?? '',
      relationship: Relationship.fromCode(d['relationship'] as String?),
      civilId: d['civilId'] as String?,
      birthDate: _date(d['birthDate']),
      gender: _gender(d['gender']),
    );
  }

  static DateTime? _date(Object? v) => DateTime.tryParse('$v');

  static Gender? _gender(Object? v) => switch (v) {
    'male' => Gender.male,
    'female' => Gender.female,
    _ => null,
  };
}
