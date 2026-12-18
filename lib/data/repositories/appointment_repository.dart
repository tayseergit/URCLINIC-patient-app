import '../mock/mock_data.dart';
import '../models/appointment.dart';

abstract interface class AppointmentRepository {
  Future<List<Appointment>> list(AppointmentsTab tab);

  /// The last loaded list of [tab] in [lang], with no request. Null when
  /// nothing is loaded yet or the data has only one language (mock).
  List<Appointment>? localized(AppointmentsTab tab, String lang);
  Future<Appointment> byNumber(int number);
  Future<void> cancel(int number);

  /// Returns the new appointment (E5).
  Future<Appointment> book();

  /// Returns the emergency booking (F3).
  Future<Appointment> bookEmergency();
}

/// In-memory for the session: a cancelled appointment leaves "القادمة"
/// (G1-CancelToast) and shows under "تم الإلغاء" as "ألغيته أنت".
class MockAppointmentRepository implements AppointmentRepository {
  final _upcoming = [...MockData.upcoming];
  final _cancelled = [...MockData.cancelled];

  @override
  List<Appointment>? localized(AppointmentsTab tab, String lang) => null;

  @override
  Future<List<Appointment>> list(AppointmentsTab tab) async => switch (tab) {
    AppointmentsTab.upcoming => List.unmodifiable(_upcoming),
    AppointmentsTab.completed => MockData.completed,
    AppointmentsTab.cancelled => List.unmodifiable(_cancelled),
  };

  @override
  Future<Appointment> byNumber(int number) async => [
    ..._upcoming,
    ...MockData.completed,
    ..._cancelled,
  ].firstWhere((a) => a.number == number);

  @override
  Future<void> cancel(int number) async {
    final i = _upcoming.indexWhere((a) => a.number == number);
    if (i < 0) return;
    final a = _upcoming.removeAt(i);
    _cancelled.insert(
      0,
      Appointment(
        number: a.number,
        isEmergency: a.isEmergency,
        dateTime: a.dateTime,
        clinicLabel: a.clinicLabel,
        doctorName: a.doctorName,
        specialty: a.specialty,
        area: a.area,
        patientName: a.patientName,
        dependantName: a.dependantName,
        status: AppointmentStatus.cancelled,
        cancelledBy: CancelledBy.you,
      ),
    );
  }

  @override
  Future<Appointment> book() async => MockData.upcoming[1];

  @override
  Future<Appointment> bookEmergency() async => MockData.upcoming[0];
}
