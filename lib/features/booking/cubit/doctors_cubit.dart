import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/doctor.dart';
import '../../../data/repositories/clinic_repository.dart';

enum DoctorsStatus { loading, ready, failure }

class DoctorsState extends Equatable {
  const DoctorsState({
    this.doctors = const [],
    this.status = DoctorsStatus.loading,
    this.offline = false,
  });

  final List<Doctor> doctors;
  final DoctorsStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  @override
  List<Object?> get props => [doctors, status, offline];
}

/// E1 doctors of one department of a branch.
class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit(this._repo, {required this.clinicId, this.departmentId})
    : super(const DoctorsState()) {
    load();
  }

  final ClinicRepository _repo;
  final String clinicId;
  final String? departmentId;

  Future<void> load() async {
    emit(const DoctorsState());
    try {
      final doctors = await _repo.doctors(
        clinicId: clinicId,
        departmentId: departmentId,
      );
      if (isClosed) return;
      emit(DoctorsState(doctors: doctors, status: DoctorsStatus.ready));
    } catch (e, s) {
      developer.log('Doctors load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        DoctorsState(status: DoctorsStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// Language switch: shows the doctors already loaded in [lang], no request.
  void relocalize(String lang) {
    if (state.status != DoctorsStatus.ready) return;
    final doctors = _repo.localizedDoctors(
      clinicId: clinicId,
      departmentId: departmentId,
      lang: lang,
    );
    if (doctors == null) return;
    emit(DoctorsState(doctors: doctors, status: DoctorsStatus.ready));
  }
}
