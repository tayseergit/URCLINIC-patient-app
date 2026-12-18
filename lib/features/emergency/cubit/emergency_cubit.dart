import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/booking.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

class EmergencyState extends Equatable {
  const EmergencyState({
    this.patientName = '',
    this.dependants = const [],
    this.dependant,
  });

  /// Account holder ("أنا").
  final String patientName;
  final List<Dependant> dependants;

  /// Selected dependant; `null` means "أنا" (F1-Me).
  final Dependant? dependant;

  @override
  List<Object?> get props => [patientName, dependants, dependant];
}

/// F1 emergency sheet: who the booking is for.
class EmergencyCubit extends Cubit<EmergencyState> {
  EmergencyCubit(this._profile) : super(const EmergencyState()) {
    _load();
  }

  final ProfileRepository _profile;

  Future<void> _load() async {
    final user = await _profile.profile();
    final dependants = await _profile.dependants();
    emit(EmergencyState(patientName: user.displayName, dependants: dependants));
  }

  /// After a patient was added from the form: refreshes the list and selects
  /// the new one (the last in the list).
  Future<void> reloadDependants() async {
    try {
      final dependants = await _profile.dependants();
      if (isClosed || dependants.isEmpty) return;
      emit(
        EmergencyState(
          patientName: state.patientName,
          dependants: dependants,
          dependant: dependants.last,
        ),
      );
    } catch (e, s) {
      developer.log('Dependants reload failed', error: e, stackTrace: s);
    }
  }

  void selectMe() => emit(
    EmergencyState(
      patientName: state.patientName,
      dependants: state.dependants,
    ),
  );

  void selectDependant(Dependant d) => emit(
    EmergencyState(
      patientName: state.patientName,
      dependants: state.dependants,
      dependant: d,
    ),
  );

  EmergencyDraft draft(Clinic clinic) => EmergencyDraft(
    clinic: clinic,
    patientName: state.patientName,
    dependant: state.dependant,
  );
}
