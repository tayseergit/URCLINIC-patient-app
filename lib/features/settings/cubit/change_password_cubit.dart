import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/repositories/auth_repository.dart';

enum ChangePasswordStatus { idle, submitting, success, failure }

enum ChangePasswordField { current, next }

enum ChangePasswordIssue { required, tooShort, wrongCurrent }

class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.status = ChangePasswordStatus.idle,
    this.issues = const {},
    this.failure,
  });

  final ChangePasswordStatus status;
  final Map<ChangePasswordField, ChangePasswordIssue> issues;
  final Failure? failure;

  bool get isSubmitting => status == ChangePasswordStatus.submitting;

  @override
  List<Object?> get props => [status, issues, failure];
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._auth) : super(const ChangePasswordState());

  final AuthRepository _auth;

  static const _minLength = 8;

  /// Local validation, matching the API (`password` is 8 to 72 characters).
  static Map<ChangePasswordField, ChangePasswordIssue> validate(
    String current,
    String next,
  ) => {
    if (current.isEmpty)
      ChangePasswordField.current: ChangePasswordIssue.required,
    if (next.isEmpty)
      ChangePasswordField.next: ChangePasswordIssue.required
    else if (next.length < _minLength)
      ChangePasswordField.next: ChangePasswordIssue.tooShort,
  };

  Future<void> submit(String current, String next) async {
    if (state.isSubmitting) return;

    final issues = validate(current, next);
    if (issues.isNotEmpty) {
      emit(ChangePasswordState(issues: issues));
      return;
    }

    emit(const ChangePasswordState(status: ChangePasswordStatus.submitting));
    try {
      await _auth.changePassword(current, next);
      if (!isClosed) {
        emit(const ChangePasswordState(status: ChangePasswordStatus.success));
      }
    } on Failure catch (failure) {
      if (isClosed) return;
      // 401 here means the current password is wrong.
      if (failure.status == 401 || failure.code == 'invalid_credentials') {
        emit(
          const ChangePasswordState(
            status: ChangePasswordStatus.failure,
            issues: {
              ChangePasswordField.current: ChangePasswordIssue.wrongCurrent,
            },
          ),
        );
        return;
      }
      emit(
        ChangePasswordState(
          status: ChangePasswordStatus.failure,
          failure: failure,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          const ChangePasswordState(
            status: ChangePasswordStatus.failure,
            failure: Failure(code: 'unknown'),
          ),
        );
      }
    }
  }
}
