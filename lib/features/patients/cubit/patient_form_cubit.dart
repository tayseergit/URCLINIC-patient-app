import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

class PatientFormState extends Equatable {
  const PatientFormState({
    this.dependant,
    this.birthDate,
    this.gender,
    this.relation,
    this.files = const [],
    this.relations = const [],
    this.loaded = false,
  });

  /// Set when editing (H6); null when adding (H5).
  final Dependant? dependant;
  final DateTime? birthDate;
  final Gender? gender;
  final String? relation;
  final List<String> files;
  final List<String> relations;
  final bool loaded;

  PatientFormState copyWith({
    Dependant? dependant,
    DateTime? birthDate,
    Gender? gender,
    String? relation,
    List<String>? files,
    List<String>? relations,
    bool? loaded,
  }) => PatientFormState(
    dependant: dependant ?? this.dependant,
    birthDate: birthDate ?? this.birthDate,
    gender: gender ?? this.gender,
    relation: relation ?? this.relation,
    files: files ?? this.files,
    relations: relations ?? this.relations,
    loaded: loaded ?? this.loaded,
  );

  @override
  List<Object?> get props => [
    dependant,
    birthDate,
    gender,
    relation,
    files,
    relations,
    loaded,
  ];
}

/// H5 add patient / H6 patient data (+ X2-FilesPicker).
class PatientFormCubit extends Cubit<PatientFormState> {
  PatientFormCubit(this._repo, {String? dependantId})
    : super(const PatientFormState()) {
    _load(dependantId);
  }

  final ProfileRepository _repo;

  Future<void> _load(String? id) async {
    final relations = _repo.relations();
    if (id == null) {
      emit(state.copyWith(relations: relations, loaded: true));
      return;
    }
    final d = await _repo.dependant(id);
    if (isClosed) return;
    emit(
      PatientFormState(
        dependant: d,
        birthDate: d.birthDate,
        gender: d.gender,
        relation: d.relation,
        files: d.files,
        relations: relations,
        loaded: true,
      ),
    );
  }

  void setBirthDate(DateTime d) => emit(state.copyWith(birthDate: d));
  void setGender(Gender g) => emit(state.copyWith(gender: g));
  void setRelation(String r) => emit(state.copyWith(relation: r));

  /// Any X2 source attaches the demo files (H5-Files).
  void addFiles() => emit(
    state.copyWith(
      files: {...state.files, ..._repo.pickedPatientFiles()}.toList(),
    ),
  );

  void removeFile(String name) =>
      emit(state.copyWith(files: [...state.files]..remove(name)));
}
