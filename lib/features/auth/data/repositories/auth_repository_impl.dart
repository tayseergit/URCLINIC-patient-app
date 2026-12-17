import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/register_params.dart';
import '../../domain/entities/verification_challenge.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/account_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._tokens);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw Failure.fromDio(e);
    } catch (e, stackTrace) {
      // Unexpected response shape, secure storage error, etc.
      debugPrint('Auth error: $e\n$stackTrace');
      throw const Failure(code: 'unknown');
    }
  }

  Future<Account> _session(Future<Json> Function() request) => _guard(() async {
        final json = await request();
        final account = AccountModel.fromJson(json['patient'] as Json);
        await _tokens.save(json['token'] as String);
        return account;
      });

  VerificationChallenge _challenge(Json j) => VerificationChallenge(
        challenge: j['challenge'] as String,
        expiresIn: j['expiresIn'] as int,
        channel: j['channel'] as String,
      );

  @override
  Future<Account> login(String email, String password) =>
      _session(() => _remote.login(email, password));

  @override
  Future<Account> restoreAccount(String email, String password) =>
      _session(() => _remote.restore(email, password));

  @override
  Future<VerificationChallenge> register(RegisterParams params) =>
      _guard(() async => _challenge(await _remote.register(params)));

  @override
  Future<Account> verifyRegistration(String challenge, String code) =>
      _session(() => _remote.verify(challenge, code));

  @override
  Future<VerificationChallenge> resendCode(String challenge) =>
      _guard(() async => _challenge(await _remote.resend(challenge)));

  @override
  Future<void> forgotPassword(String email) =>
      _guard(() => _remote.forgotPassword(email));

  @override
  Future<void> resetPassword(String email, String token, String password) =>
      _guard(() => _remote.resetPassword(email, token, password));

  @override
  Future<Account?> currentAccount() async {
    if (await _tokens.read() == null) return null;
    return _guard(() async => AccountModel.fromJson(await _remote.me()));
  }

  @override
  Future<void> logout() async {
    try {
      await _guard(_remote.logout);
    } finally {
      await _tokens.clear();
    }
  }
}