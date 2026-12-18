import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/account.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/repositories/auth_repository.dart';

enum OtpStatus { idle, submitting, success, failure }

class OtpState extends Equatable {
  const OtpState({
    required this.challenge,
    this.code = '',
    this.secondsLeft = OtpCubit.resendSeconds,
    this.status = OtpStatus.idle,
    this.account,
    this.failure,
  });

  final VerificationChallenge challenge;
  final String code;
  final int secondsLeft;
  final OtpStatus status;
  final Account? account;
  final Failure? failure;

  bool get isSubmitting => status == OtpStatus.submitting;

  /// The server rejected the entered code (shown inline, not as a snackbar).
  bool get codeRejected => failure?.code == 'invalid_code';

  OtpState copyWith({
    VerificationChallenge? challenge,
    String? code,
    int? secondsLeft,
    OtpStatus? status,
    Account? account,
    Failure? failure,
    bool clearFailure = false,
  }) => OtpState(
    challenge: challenge ?? this.challenge,
    code: code ?? this.code,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    status: status ?? this.status,
    account: account ?? this.account,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    challenge,
    code,
    secondsLeft,
    status,
    account,
    failure,
  ];
}

class OtpCubit extends Cubit<OtpState> {
  OtpCubit(this._auth, {required VerificationChallenge challenge})
    : super(OtpState(challenge: challenge)) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed && state.secondsLeft > 0) {
        emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
      }
    });
  }

  static const length = 6;
  static const resendSeconds = 30;

  final AuthRepository _auth;
  late final Timer _timer;

  void setCode(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final code = digits.length > length ? digits.substring(0, length) : digits;
    emit(state.copyWith(code: code, clearFailure: true));
  }

  Future<void> verify() async {
    if (state.isSubmitting || state.code.length != length) return;
    emit(state.copyWith(status: OtpStatus.submitting, clearFailure: true));
    try {
      final account = await _auth.verifyRegistration(
        state.challenge.challenge,
        state.code,
      );
      if (!isClosed) {
        emit(state.copyWith(status: OtpStatus.success, account: account));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(status: OtpStatus.failure, failure: failure));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: OtpStatus.failure,
            failure: const Failure(code: 'unknown'),
          ),
        );
      }
    }
  }

  Future<void> resend() async {
    if (state.isSubmitting || state.secondsLeft > 0) return;
    emit(state.copyWith(status: OtpStatus.submitting, clearFailure: true));
    try {
      final challenge = await _auth.resendCode(state.challenge.challenge);
      if (!isClosed) {
        emit(
          state.copyWith(
            challenge: challenge,
            code: '',
            secondsLeft: resendSeconds,
            status: OtpStatus.idle,
          ),
        );
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(status: OtpStatus.failure, failure: failure));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: OtpStatus.failure,
            failure: const Failure(code: 'unknown'),
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
