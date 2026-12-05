import 'package:equatable/equatable.dart';

import 'clinic.dart';
import 'doctor.dart';
import 'patient.dart';

/// Choices made in the booking form (E3), carried to the summary (E4)
/// and the success screen (E5).
class BookingDraft extends Equatable {
  const BookingDraft({
    required this.doctor,
    required this.clinic,
    required this.department,
    required this.dateTime,
    required this.patientName,
    this.dependant,
    this.medicalHistory = '',
    this.reportFile,
  });

  final Doctor doctor;
  final Clinic clinic;

  /// "تقويم الأسنان"
  final String department;
  final DateTime dateTime;

  /// Account holder ("مريم تجريبي").
  final String patientName;

  /// Set when booking for a dependant.
  final Dependant? dependant;
  final String medicalHistory;
  final String? reportFile;

  @override
  List<Object?> get props => [doctor, clinic, dateTime, dependant];
}
