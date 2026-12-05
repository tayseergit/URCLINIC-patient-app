import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/patient.dart';
import '../../../data/repositories/auth_repository.dart';

class SignupState extends Equatable {
  const SignupState({this.birthDate, this.gender, this.agreed = false});

  final DateTime? birthDate;
  final Gender? gender;
  final bool agreed;

  SignupState copyWith({DateTime? birthDate, Gender? gender, bool? agreed}) =>
      SignupState(
        birthDate: birthDate ?? this.birthDate,
        gender: gender ?? this.gender,
        agreed: agreed ?? this.agreed,
      );

  @override
  List<Object?> get props => [birthDate, gender, agreed];
}

/// A3 (empty form) and A4 (prefilled after Apple/Google, terms already
/// accepted). No validation in the demo.
class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._auth, {bool agreed = false})
      : super(SignupState(agreed: agreed));

  final AuthRepository _auth;

  void setBirthDate(DateTime d) => emit(state.copyWith(birthDate: d));
  void setGender(Gender g) => emit(state.copyWith(gender: g));
  void setAgreed(bool v) => emit(state.copyWith(agreed: v));

  Future<void> submit() => _auth.signup();
}
