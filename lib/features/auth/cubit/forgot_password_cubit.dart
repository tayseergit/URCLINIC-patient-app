import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/repositories/auth_repository.dart';

enum ForgotPasswordStatus { idle, submitting, success, failure }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.idle,
    this.failure,
  });

  final ForgotPasswordStatus status;
  final Failure? failure;

  bool get isSubmitting => status == ForgotPasswordStatus.submitting;

  @override
  List<Object?> get props => [status, failure];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._auth) : super(const ForgotPasswordState());

  final AuthRepository _auth;

  Future<void> send(String email) async {
    if (state.isSubmitting) return;
    emit(const ForgotPasswordState(status: ForgotPasswordStatus.submitting));

    try {
      await _auth.forgotPassword(email.trim());
      if (!isClosed) {
        emit(const ForgotPasswordState(status: ForgotPasswordStatus.success));
      }
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          ForgotPasswordState(
            status: ForgotPasswordStatus.failure,
            failure: failure,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const ForgotPasswordState(
            status: ForgotPasswordStatus.failure,
            failure: Failure(code: 'unknown'),
          ),
        );
      }
    }
  }
}
