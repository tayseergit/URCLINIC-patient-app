import '../mock/mock_data.dart';
import '../models/appointment.dart';
import '../models/booking.dart';

abstract interface class AppointmentRepository {
  Future<List<Appointment>> list(AppointmentsTab tab);

  /// The last loaded list of [tab] in [lang], with no request. Null when
  /// nothing is loaded yet or the data has only one language (mock).
  List<Appointment>? localized(AppointmentsTab tab, String lang);
  Future<Appointment> byNumber(int number, {bool emergency = false});
  Future<void> cancel(int number);

  /// Books [request] and returns the new appointment number (E5).
  Future<int> book(BookingRequest request);

  /// Creates (or returns the already open) emergency request at branch
  /// [clinicId], for the account holder or for dependant [dependantId] (F3).
  Future<EmergencyReceipt> bookEmergency({
    required String clinicId,
    String? dependantId,
  });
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
  Future<Appointment> byNumber(int number, {bool emergency = false}) async => [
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
        holderName: a.holderName,
        status: AppointmentStatus.cancelled,
        cancelledBy: CancelledBy.you,
      ),
    );
  }

  @override
  Future<int> book(BookingRequest request) async => MockData.upcoming[1].number;

  @override
  Future<EmergencyReceipt> bookEmergency({
    required String clinicId,
    String? dependantId,
  }) async => EmergencyReceipt(
    number: MockData.upcoming[0].number,
    createdAt: MockData.upcoming[0].dateTime,
  );
}
