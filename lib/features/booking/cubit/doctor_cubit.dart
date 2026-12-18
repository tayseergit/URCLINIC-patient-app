import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/doctor.dart';
import '../../../data/repositories/clinic_repository.dart';

enum DoctorStatus { loading, ready, failure }

class DoctorState extends Equatable {
  const DoctorState({
    this.doctor,
    this.status = DoctorStatus.loading,
    this.offline = false,
  });

  final Doctor? doctor;
  final DoctorStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  @override
  List<Object?> get props => [doctor, status, offline];
}

/// E2 doctor details.
class DoctorCubit extends Cubit<DoctorState> {
  DoctorCubit(this._repo, {required this.clinicId, required this.doctorId})
    : super(const DoctorState()) {
    load();
  }

  final ClinicRepository _repo;
  final String clinicId;
  final String doctorId;

  Future<void> load() async {
    emit(const DoctorState());
    try {
      final doctor = await _repo.doctor(clinicId: clinicId, id: doctorId);
      if (isClosed) return;
      emit(DoctorState(doctor: doctor, status: DoctorStatus.ready));
    } catch (e, s) {
      developer.log('Doctor load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        DoctorState(status: DoctorStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// Language switch: shows the doctor already loaded in [lang], no request.
  void relocalize(String lang) {
    if (state.status != DoctorStatus.ready) return;
    final doctor = _repo.localizedDoctor(
      clinicId: clinicId,
      id: doctorId,
      lang: lang,
    );
    if (doctor == null) return;
    emit(DoctorState(doctor: doctor, status: DoctorStatus.ready));
  }
}
