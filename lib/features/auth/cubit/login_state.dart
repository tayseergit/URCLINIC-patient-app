import 'package:equatable/equatable.dart';

import '../../../core/error/failure.dart';

enum LoginStatus { idle, submitting, success, failure }

enum EmailIssue { empty, invalid }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.idle,
    this.emailIssue,
    this.passwordMissing = false,
    this.failure,
  });

  final LoginStatus status;

  /// Client-side validation results. The view turns them into text.
  final EmailIssue? emailIssue;
  final bool passwordMissing;

  /// Set only when [status] is [LoginStatus.failure].
  final Failure? failure;

  bool get isSubmitting => status == LoginStatus.submitting;

  @override
  List<Object?> get props => [status, emailIssue, passwordMissing, failure];
}
