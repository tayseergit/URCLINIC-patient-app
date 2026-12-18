import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

/// H1 / H2: the account holder.
class ProfileCubit extends Cubit<UserProfile?> {
  ProfileCubit(ProfileRepository repo) : super(null) {
    repo
        .profile()
        .then((p) {
          if (!isClosed) emit(p);
        })
        .catchError((Object e, StackTrace s) {
          developer.log('Profile load failed', error: e, stackTrace: s);
        });
  }
}

class MedicalState extends Equatable {
  const MedicalState({this.answers = const {}, this.files = const []});

  /// Question → yes / no / unanswered.
  final Map<String, bool?> answers;
  final List<String> files;

  @override
  List<Object?> get props => [answers, files];
}

/// H3 medical file: yes/no answers and documents.
class MedicalCubit extends Cubit<MedicalState> {
  MedicalCubit(this._repo, {bool filled = false})
    : super(const MedicalState()) {
    _repo.medical().then((m) {
      if (isClosed) return;
      emit(MedicalState(answers: m.questions, files: m.files));
      if (filled) {
        final q = m.questions.keys.toList();
        // Demo H3-Medical-Filled: الضغط "لا", السكر "نعم".
        if (q.length >= 2) {
          answer(q[0], false);
          answer(q[1], true);
        }
        addFiles();
      }
    });
  }

  final ProfileRepository _repo;

  void answer(String question, bool value) => emit(
    MedicalState(
      answers: {...state.answers, question: value},
      files: state.files,
    ),
  );

  /// "إضافة ملفات طبية": the demo goes straight to the filled state.
  void addFiles() => emit(
    MedicalState(
      answers: state.answers,
      files: {...state.files, ..._repo.pickedMedicalFiles()}.toList(),
    ),
  );

  void removeFile(String name) => emit(
    MedicalState(answers: state.answers, files: [...state.files]..remove(name)),
  );
}
