import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/patient.dart';
import '../../../data/repositories/auth_repository.dart';

enum LoginStatus { idle, submitting, success }

/// A2. No validation in the demo: any input signs in.
class LoginCubit extends Cubit<LoginStatus> {
  LoginCubit(this._auth) : super(LoginStatus.idle);

  final AuthRepository _auth;

  Future<void> login({required String email, required String password}) async {
    emit(LoginStatus.submitting);
    await _auth.login(email: email, password: password);
    emit(LoginStatus.success);
  }

  Future<UserProfile> socialLogin() => _auth.socialLogin();
}
