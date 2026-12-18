import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

enum PatientFormStatus {
  loading,
  ready,

  /// The dependant could not be loaded (edit only): full-screen error.
  loadFailed,
  saving,

  /// Saved: the screen goes back to the one that opened it.
  saved,

  /// The save failed: the form stays, with [PatientFormState.failure].
  saveFailed,
}

class PatientFormState extends Equatable {
  const PatientFormState({
    this.dependant,
    this.firstName = '',
    this.secondName = '',
    this.lastName = '',
    this.civilId = '',
    this.birthDate,
    this.gender,
    this.relationship,
    this.files = const [],
    this.status = PatientFormStatus.loading,
    this.failure,
    this.offline = false,
  });

  /// Set when editing (H6); null when adding (H5).
  final Dependant? dependant;
  final String firstName;
  final String secondName;
  final String lastName;
  final String civilId;
  final DateTime? birthDate;
  final Gender? gender;
  final Relationship? relationship;
  final List<String> files;
  final PatientFormStatus status;
  final Failure? failure;

  /// [PatientFormStatus.loadFailed] because there is no internet.
  final bool offline;

  bool get isSaving => status == PatientFormStatus.saving;

  PatientFormState copyWith({
    Dependant? dependant,
    String? firstName,
    String? secondName,
    String? lastName,
    String? civilId,
    DateTime? birthDate,
    Gender? gender,
    Relationship? relationship,
    List<String>? files,
    PatientFormStatus? status,
    Failure? failure,
    bool? offline,
  }) => PatientFormState(
    dependant: dependant ?? this.dependant,
    firstName: firstName ?? this.firstName,
    secondName: secondName ?? this.secondName,
    lastName: lastName ?? this.lastName,
    civilId: civilId ?? this.civilId,
    birthDate: birthDate ?? this.birthDate,
    gender: gender ?? this.gender,
    relationship: relationship ?? this.relationship,
    files: files ?? this.files,
    status: status ?? this.status,
    failure: failure,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [
    dependant,
    firstName,
    secondName,
    lastName,
    civilId,
    birthDate,
    gender,
    relationship,
    files,
    status,
    failure,
    offline,
  ];
}

/// H5 add patient / H6 patient data (+ X2-FilesPicker).
class PatientFormCubit extends Cubit<PatientFormState> {
  PatientFormCubit(this._repo, {this.dependantId})
    : super(const PatientFormState()) {
    load();
  }

  final ProfileRepository _repo;

  /// Null = add (H5); set = edit (H6).
  final String? dependantId;

  Future<void> load() async {
    final id = dependantId;
    if (id == null) {
      emit(state.copyWith(status: PatientFormStatus.ready));
      return;
    }
    emit(state.copyWith(status: PatientFormStatus.loading, offline: false));
    try {
      final d = await _repo.dependant(id);
      if (isClosed) return;
      emit(
        PatientFormState(
          dependant: d,
          firstName: d.firstName,
          secondName: d.secondName,
          lastName: d.lastName,
          civilId: d.civilId ?? '',
          birthDate: d.birthDate,
          gender: d.gender,
          relationship: d.relationship,
          files: d.files,
          status: PatientFormStatus.ready,
        ),
      );
    } catch (e, s) {
      developer.log('Dependant load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PatientFormStatus.loadFailed,
          offline: isNetworkError(e),
        ),
      );
    }
  }

  void setFirstName(String v) => emit(state.copyWith(firstName: v));
  void setSecondName(String v) => emit(state.copyWith(secondName: v));
  void setLastName(String v) => emit(state.copyWith(lastName: v));
  void setCivilId(String v) => emit(state.copyWith(civilId: v));
  void setBirthDate(DateTime d) => emit(state.copyWith(birthDate: d));
  void setGender(Gender g) => emit(state.copyWith(gender: g));
  void setRelationship(Relationship r) => emit(state.copyWith(relationship: r));

  /// Any X2 source attaches the demo files (H5-Files).
  void addFiles() => emit(
    state.copyWith(
      files: {...state.files, ..._repo.pickedPatientFiles()}.toList(),
    ),
  );

  void removeFile(String name) =>
      emit(state.copyWith(files: [...state.files]..remove(name)));

  /// POST /dependants (add) or PUT /dependants/{id} (edit).
  Future<void> save() async {
    if (state.isSaving) return;
    final s = state;
    final birthDate = s.birthDate;
    final gender = s.gender;
    final relationship = s.relationship;
    if (s.firstName.trim().isEmpty ||
        s.secondName.trim().isEmpty ||
        s.lastName.trim().isEmpty ||
        s.civilId.trim().isEmpty ||
        birthDate == null ||
        gender == null ||
        relationship == null) {
      emit(
        s.copyWith(
          status: PatientFormStatus.saveFailed,
          failure: const Failure(code: 'validation'),
        ),
      );
      return;
    }

    emit(s.copyWith(status: PatientFormStatus.saving));
    final input = DependantInput(
      firstName: s.firstName.trim(),
      secondName: s.secondName.trim(),
      lastName: s.lastName.trim(),
      civilId: s.civilId.trim(),
      birthDate: birthDate,
      gender: gender,
      relationship: relationship,
    );
    try {
      if (dependantId == null) {
        await _repo.addDependant(input);
      } else {
        await _repo.updateDependant(dependantId!, input);
      }
      if (!isClosed) emit(state.copyWith(status: PatientFormStatus.saved));
    } catch (e, st) {
      developer.log('Dependant save failed', error: e, stackTrace: st);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PatientFormStatus.saveFailed,
          failure: e is DioException
              ? Failure.fromDio(e)
              : const Failure(code: 'unknown'),
        ),
      );
    }
  }
}
