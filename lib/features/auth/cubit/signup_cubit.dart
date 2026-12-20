import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/register_params.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/repositories/auth_repository.dart';
import 'signup_validator.dart';

enum SignupStatus { initial, submitting, success, failure }

class SignupState extends Equatable {
  const SignupState({
    this.birthDate,
    this.gender,
    this.agreed = false,
    this.status = SignupStatus.initial,
    this.errors = const {},
    this.challenge,
    this.failure,
    this.attempt = 0,
  });

  final DateTime? birthDate;
  final Gender? gender;
  final bool agreed;
  final SignupStatus status;
  final Map<SignupField, SignupIssue> errors;
  final VerificationChallenge? challenge;
  final Failure? failure;

  /// Number of submit presses; lets the view react to every press.
  final int attempt;

  bool get isSubmitting => status == SignupStatus.submitting;

  SignupState copyWith({
    DateTime? birthDate,
    Gender? gender,
    bool? agreed,
    SignupStatus? status,
    Map<SignupField, SignupIssue>? errors,
    VerificationChallenge? challenge,
    Failure? failure,
    bool clearFailure = false,
    bool clearChallenge = false,
    int? attempt,
  }) {
    return SignupState(
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      agreed: agreed ?? this.agreed,
      status: status ?? this.status,
      errors: errors ?? this.errors,
      challenge: clearChallenge ? null : challenge ?? this.challenge,
      failure: clearFailure ? null : failure ?? this.failure,
      attempt: attempt ?? this.attempt,
    );
  }

  @override
  List<Object?> get props => [
    birthDate,
    gender,
    agreed,
    status,
    errors,
    challenge,
    failure,
    attempt,
  ];
}

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._auth, {bool agreed = false})
    : super(SignupState(agreed: agreed)) {
    // A "taken" error is stale as soon as the user edits that field.
    for (final entry in _serverFields.values) {
      _controllerOf(entry).addListener(() => _clearTaken(entry));
    }
  }

  final AuthRepository _auth;

  /// Server field names (response `errors` keys) mapped to form fields.
  static const _serverFields = {
    'email': SignupField.email,
    'phone': SignupField.phone,
    'civilId': SignupField.civilId,
  };

  final firstName = TextEditingController();
  final middleName = TextEditingController();
  final familyName = TextEditingController();
  final civilId = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  void setBirthDate(DateTime date) => emit(
    state.copyWith(birthDate: date, errors: _without(SignupField.birthDate)),
  );

  void setGender(Gender gender) => emit(
    state.copyWith(gender: gender, errors: _without(SignupField.gender)),
  );

  void setAgreed(bool value) =>
      emit(state.copyWith(agreed: value, errors: _without(SignupField.terms)));

  Future<void> submit() async {
    if (state.isSubmitting) return;

    final errors = _validate();
    emit(
      state.copyWith(
        status: SignupStatus.initial,
        errors: errors,
        clearFailure: true,
        clearChallenge: true,
        attempt: state.attempt + 1,
      ),
    );
    if (errors.isNotEmpty) return;

    emit(state.copyWith(status: SignupStatus.submitting));

    try {
      final challenge = await _auth.register(_buildParams());
      if (isClosed) return;
      emit(state.copyWith(status: SignupStatus.success, challenge: challenge));
    } on Failure catch (failure) {
      _fail(failure);
    } catch (_) {
      _fail(const Failure(code: 'unknown'));
    }
  }

  Map<SignupField, SignupIssue> _validate() => SignupValidator.validate(
    firstName: firstName.text,
    middleName: middleName.text,
    familyName: familyName.text,
    civilId: civilId.text,
    email: email.text,
    phone: phone.text,
    password: password.text,
    birthDate: state.birthDate,
    hasGender: state.gender != null,
    agreed: state.agreed,
  );

  Map<SignupField, SignupIssue> _without(SignupField field) =>
      Map.of(state.errors)..remove(field);

  RegisterParams _buildParams() => RegisterParams(
    firstName: firstName.text.trim(),
    middleName: middleName.text.trim(),
    familyName: familyName.text.trim(),
    gender: state.gender == Gender.male ? 'male' : 'female',
    birthDate: state.birthDate!,
    civilId: civilId.text.trim(),
    email: email.text.trim(),
    password: password.text,
    phone: phone.text.trim(),
    acceptTerms: state.agreed,
  );

  TextEditingController _controllerOf(SignupField field) => switch (field) {
    SignupField.email => email,
    SignupField.phone => phone,
    _ => civilId,
  };

  void _clearTaken(SignupField field) {
    if (isClosed || state.errors[field] != SignupIssue.taken) return;
    emit(state.copyWith(errors: _without(field)));
  }

  /// Field errors the server reported (e.g. `account_exists`).
  Map<SignupField, SignupIssue> _serverErrors(Failure failure) => {
    for (final entry in failure.fieldErrors.entries)
      ?_serverFields[entry.key]: SignupIssue.taken,
  };

  void _fail(Failure failure) {
    if (isClosed) return;
    final fieldErrors = failure.code == 'account_exists'
        ? _serverErrors(failure)
        : const <SignupField, SignupIssue>{};
    emit(
      state.copyWith(
        status: SignupStatus.failure,
        failure: failure,
        errors: {...state.errors, ...fieldErrors},
      ),
    );
  }

  @override
  Future<void> close() {
    for (final controller in [
      firstName,
      middleName,
      familyName,
      civilId,
      email,
      phone,
      password,
    ]) {
      controller.dispose();
    }
    return super.close();
  }
}
