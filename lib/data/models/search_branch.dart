import 'package:equatable/equatable.dart';

import 'clinic.dart';
import 'doctor.dart';

/// One branch as the local search sees it: the clinic (departments with
/// their services, emergency, offers, insurance) and its doctors.
class SearchBranch extends Equatable {
  const SearchBranch({required this.clinic, this.doctors = const []});

  final Clinic clinic;
  final List<Doctor> doctors;

  @override
  List<Object?> get props => [clinic, doctors];
}
