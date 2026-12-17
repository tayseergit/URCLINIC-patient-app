import 'package:dio/dio.dart';

import 'api_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient(this._tokens, {this.onSessionExpired, this.locale = 'ar'}) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          options.headers['X-Locale'] = locale;
          handler.next(options);
        },
        onError: (error, handler) async {
          // A 401 on a request without a token is just wrong credentials.
          final hadToken =
              error.requestOptions.headers.containsKey('Authorization');
          if (error.response?.statusCode == 401 && hadToken) {
            await _tokens.clear();
            onSessionExpired?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStorage _tokens;
  final void Function()? onSessionExpired;
  String locale;

  final dio = Dio(
   BaseOptions(
  baseUrl: ApiConfig.baseUrl,
  connectTimeout: const Duration(seconds: 15),
  sendTimeout: const Duration(seconds: 15),
  receiveTimeout: const Duration(seconds: 20),
  headers: {'Accept': 'application/json'},
),
  );
}