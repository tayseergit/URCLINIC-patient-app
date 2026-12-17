import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/verification_challenge.dart';
import '../domain/repositories/auth_repository.dart';

class OtpState extends Equatable {
  const OtpState({this.code = '', this.secondsLeft = OtpCubit.resendSeconds});

  final String code;
  final int secondsLeft;

  OtpState copyWith({String? code, int? secondsLeft}) => OtpState(
    code: code ?? this.code,
    secondsLeft: secondsLeft ?? this.secondsLeft,
  );

  @override
  List<Object?> get props => [code, secondsLeft];
}

/// A5. Entering any 4 digits verifies (demo: "رمز التحقق" → A6).
class OtpCubit extends Cubit<OtpState> {
  OtpCubit(this._auth, {required this.challenge}) : super(const OtpState()) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.secondsLeft > 0) {
        emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
      }
    });
  }

  static const length = 6;
  static const resendSeconds = 30;

  final AuthRepository _auth;
  final VerificationChallenge challenge;
  late final Timer _timer;

  /// Returns true when the code is complete and verified.
  Future<bool> setCode(String code) async {
    emit(state.copyWith(code: code));
    if (code.length < length) return false;
    await _auth.verifyRegistration(challenge.challenge, code);
    return true;
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
