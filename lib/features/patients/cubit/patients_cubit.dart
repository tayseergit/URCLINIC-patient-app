import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

enum PatientsStatus { loading, ready, failure }

class PatientsState extends Equatable {
  const PatientsState({
    this.items = const [],
    this.status = PatientsStatus.loading,
    this.offline = false,
  });

  final List<Dependant> items;
  final PatientsStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  @override
  List<Object?> get props => [items, status, offline];
}

/// H4 "إدارة المريض": the account's dependants.
class PatientsCubit extends Cubit<PatientsState> {
  PatientsCubit(this._repo) : super(const PatientsState()) {
    load();
  }

  final ProfileRepository _repo;

  /// The first load (and a retry after a failure) shows the skeleton; a
  /// reload after add / edit keeps the list and updates it silently.
  Future<void> load() async {
    final hasList = state.status == PatientsStatus.ready;
    if (!hasList) emit(const PatientsState());
    try {
      final items = await _repo.dependants();
      if (isClosed) return;
      emit(PatientsState(items: items, status: PatientsStatus.ready));
    } catch (e, s) {
      developer.log('Dependants load failed', error: e, stackTrace: s);
      if (isClosed || hasList) return;
      emit(
        PatientsState(
          status: PatientsStatus.failure,
          offline: isNetworkError(e),
        ),
      );
    }
  }
}
