
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/patient.dart';
import '../domain/entities/register_params.dart';
import '../domain/entities/verification_challenge.dart';
import '../domain/repositories/auth_repository.dart';

enum SignupStatus {
  initial,
  submitting,
  success,
  failure,
}

class SignupState extends Equatable {
  const SignupState({
    this.birthDate,
    this.gender,
    this.agreed = false,
    this.status = SignupStatus.initial,
    this.challenge,
    this.failure,
  });

  final DateTime? birthDate;
  final Gender? gender;
  final bool agreed;

  final SignupStatus status;
  final VerificationChallenge? challenge;
  final Failure? failure;

  bool get isSubmitting => status == SignupStatus.submitting;

  SignupState copyWith({
    DateTime? birthDate,
    Gender? gender,
    bool? agreed,
    SignupStatus? status,
    VerificationChallenge? challenge,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SignupState(
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      agreed: agreed ?? this.agreed,
      status: status ?? this.status,
      challenge: challenge ?? this.challenge,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
        birthDate,
        gender,
        agreed,
        status,
        challenge,
        failure,
      ];
}

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(
    this._auth, {
    bool agreed = false,
  }) : super(SignupState(agreed: agreed));

  final AuthRepository _auth;

  void setBirthDate(DateTime date) {
    emit(state.copyWith(birthDate: date));
  }

  void setGender(Gender gender) {
    emit(state.copyWith(gender: gender));
  }

  void setAgreed(bool value) {
    emit(state.copyWith(agreed: value));
  }

  Future<void> submit({
    required String firstName,
    required String middleName,
    required String familyName,
    required String civilId,
    required String email,
    required String password,
    required String phone,
  }) async {
    if (state.isSubmitting) return;

    if (state.birthDate == null ||
        state.gender == null ||
        !state.agreed) {
      return;
    }

    final params = RegisterParams(
      firstName: firstName.trim(),
      middleName: middleName.trim(),
      familyName: familyName.trim(),
      gender: state.gender == Gender.male ? 'male' : 'female',
      birthDate: state.birthDate!,
      civilId: civilId.trim(),
      email: email.trim(),
      password: password,
      phone: phone.trim(),
      acceptTerms: state.agreed,
    );

    if (params.firstName.isEmpty ||
        params.middleName.isEmpty ||
        params.familyName.isEmpty ||
        !RegExp(r'^\d{12}$').hasMatch(params.civilId) ||
        params.email.isEmpty ||
        params.password.isEmpty ||
        params.phone.isEmpty) {
      return;
    }

    emit(state.copyWith(
      status: SignupStatus.submitting,
      clearFailure: true,
    ));

    try {
      final challenge = await _auth.register(params);

      if (isClosed) return;

      emit(state.copyWith(
        status: SignupStatus.success,
        challenge: challenge,
      ));
    } on Failure catch (failure) {
      if (isClosed) return;

      emit(state.copyWith(
        status: SignupStatus.failure,
        failure: failure,
      ));
    } catch (_) {
      if (isClosed) return;

      emit(state.copyWith(
        status: SignupStatus.failure,
        failure: const Failure(code: 'unknown'),
      ));
    }
  }
}
