import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/auth_repository.dart';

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
  OtpCubit(this._auth) : super(const OtpState()) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.secondsLeft > 0) {
        emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
      }
    });
  }

  static const length = 4;
  static const resendSeconds = 30;

  final AuthRepository _auth;
  late final Timer _timer;

  /// Returns true when the code is complete and verified.
  Future<bool> setCode(String code) async {
    emit(state.copyWith(code: code));
    if (code.length < length) return false;
    await _auth.verifyOtp(code);
    return true;
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
