import 'package:equatable/equatable.dart';

enum AppointmentStatus {
  /// "مؤكد"
  confirmed,

  /// Emergency: "توجّه للعيادة"
  goToClinic,

  /// Completed with no status tag.
  completed,

  /// "تم الحضور"
  attended,

  /// "لم يتم الحضور"
  noShow,

  /// Emergency: "وصل"
  arrived,

  /// Emergency: "ما وصل"
  notArrived,

  /// "ملغي"
  cancelled,
}

enum CancelledBy {
  /// "ألغته العيادة"
  clinic,

  /// "ألغيته أنت"
  you,

  /// "انلغى بسبب حذف الحساب"
  accountDeletion,
}

enum AppointmentsTab { upcoming, completed, cancelled }

class Appointment extends Equatable {
  const Appointment({
    required this.number,
    required this.dateTime,
    required this.clinicLabel,
    required this.status,
    this.isEmergency = false,
    this.doctorName,
    this.specialty,
    this.area,
    this.clinicPhone,
    this.patientName = 'مريم تجريبي',
    this.dependantName,
    this.holderName,
    this.cancelledBy,
    this.cancelReason,
  });

  final int number;
  final bool isEmergency;
  final DateTime dateTime;
  final String clinicLabel;
  final String? doctorName;
  final String? specialty;
  final String? area;

  /// Branch phone, used by "تواصل معنا".
  final String? clinicPhone;

  /// Account holder name.
  final String patientName;

  /// Set when the appointment is for a dependant.
  final String? dependantName;

  /// Account holder name, sent as `patient.holder` when the patient is a
  /// dependant.
  final String? holderName;
  final AppointmentStatus status;
  final CancelledBy? cancelledBy;
  final String? cancelReason;

  bool get isForDependant => dependantName != null;

  @override
  List<Object?> get props => [
    number,
    status,
    isEmergency,
    dateTime,
    clinicLabel,
    doctorName,
    specialty,
    area,
    clinicPhone,
    patientName,
    dependantName,
    holderName,
    cancelledBy,
    cancelReason,
  ];
}
