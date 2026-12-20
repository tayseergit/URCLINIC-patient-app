import 'package:dio/dio.dart';

import '../models/register_params.dart';

typedef Json = Map<String, dynamic>;

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<Json> _post(String path, [Json? body]) async {
    final res = await _dio.post<dynamic>(path, data: body);
    return res.data is Map ? res.data as Json : <String, dynamic>{};
  }

  Future<Json> login(String email, String password) =>
      _post('/login', {'email': email, 'password': password});

  Future<Json> restore(String email, String password) =>
      _post('/account/restore', {'email': email, 'password': password});

  Future<Json> register(RegisterParams p) => _post('/register', {
    'name': {
      'first': p.firstName,
      'middle': p.middleName,
      'family': p.familyName,
    },
    'gender': p.gender,
    'birthDate': p.birthDate.toIso8601String().substring(0, 10),
    'civilId': p.civilId,
    'email': p.email,
    'password': p.password,
    'phone': p.phone,
    'acceptTerms': p.acceptTerms,
  });

  Future<Json> verify(String challenge, String code) =>
      _post('/register/verify', {'challenge': challenge, 'code': code});

  Future<Json> resend(String challenge) =>
      _post('/register/resend', {'challenge': challenge});

  Future<void> forgotPassword(String email) =>
      _post('/password/forgot', {'email': email});

  Future<void> resetPassword(String email, String token, String password) =>
      _post('/password/reset', {
        'email': email,
        'token': token,
        'password': password,
      });

  Future<void> changePassword(String current, String next) => _dio.put<dynamic>(
    '/me/password',
    data: {'currentPassword': current, 'password': next},
  );

  Future<Json> me() async => (await _dio.get<Json>('/me')).data!;

  Future<void> logout() => _post('/logout');
}
