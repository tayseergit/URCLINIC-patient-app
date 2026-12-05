import '../mock/mock_data.dart';
import '../models/appointment.dart';

abstract interface class AppointmentRepository {
  Future<List<Appointment>> list(AppointmentsTab tab);
  Future<Appointment> byNumber(int number);
  Future<void> cancel(int number);

  /// Returns the new appointment (E5).
  Future<Appointment> book();

  /// Returns the emergency booking (F3).
  Future<Appointment> bookEmergency();
}

class MockAppointmentRepository implements AppointmentRepository {
  @override
  Future<List<Appointment>> list(AppointmentsTab tab) async => switch (tab) {
        AppointmentsTab.upcoming => MockData.upcoming,
        AppointmentsTab.completed => MockData.completed,
        AppointmentsTab.cancelled => MockData.cancelled,
      };

  @override
  Future<Appointment> byNumber(int number) async => [
        ...MockData.upcoming,
        ...MockData.completed,
        ...MockData.cancelled,
      ].firstWhere((a) => a.number == number);

  /// The demo keeps the lists unchanged after cancelling (G1-CancelToast).
  @override
  Future<void> cancel(int number) async {}

  @override
  Future<Appointment> book() async => MockData.upcoming[1];

  @override
  Future<Appointment> bookEmergency() async => MockData.upcoming[0];
}
