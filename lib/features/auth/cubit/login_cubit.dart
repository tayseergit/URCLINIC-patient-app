import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/account.dart';
import '../../../data/repositories/auth_repository.dart';
import 'login_state.dart';

export 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._auth) : super(const LoginState());

  final AuthRepository _auth;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> login({required String email, required String password}) =>
      _submit(email, password, _auth.login);

  /// For accounts that are pending deletion.
  Future<void> restoreAccount({
    required String email,
    required String password,
  }) => _submit(email, password, _auth.restoreAccount);

  Future<void> _submit(
    String email,
    String password,
    Future<Account> Function(String email, String password) request,
  ) async {
    if (state.isSubmitting) return;

    final trimmedEmail = email.trim();
    final emailIssue = _validateEmail(trimmedEmail);
    final passwordMissing = password.isEmpty;

    if (emailIssue != null || passwordMissing) {
      emit(
        LoginState(emailIssue: emailIssue, passwordMissing: passwordMissing),
      );
      return;
    }

    emit(const LoginState(status: LoginStatus.submitting));

    try {
      final account = await request(trimmedEmail, password);
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.success, account: account));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.failure, failure: failure));
    }
  }

  EmailIssue? _validateEmail(String email) {
    if (email.isEmpty) return EmailIssue.empty;
    if (!_emailPattern.hasMatch(email)) return EmailIssue.invalid;
    return null;
  }
}
