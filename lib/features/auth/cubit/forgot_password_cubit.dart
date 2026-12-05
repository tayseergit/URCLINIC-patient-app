import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/auth_repository.dart';

/// A7. Holds nothing but the action; the sent screen gets the email as extra.
class ForgotPasswordCubit extends Cubit<void> {
  ForgotPasswordCubit(this._auth) : super(null);

  final AuthRepository _auth;

  Future<void> send(String email) => _auth.sendPasswordReset(email);
}
