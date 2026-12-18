import 'package:dio/dio.dart';

import '../models/appointment.dart';
import 'appointment_repository.dart';

/// Appointments from the API. The API returns only branchId / doctorId,
/// so clinic and doctor names come from GET /branches/{id} (cached per list call).
class ApiAppointmentRepository implements AppointmentRepository {
  ApiAppointmentRepository(this._dio);

  final Dio _dio;

  /// Booking is not connected yet; it still uses the mock.
  final _mock = MockAppointmentRepository();
  final _branches = <int, Future<Map<String, dynamic>?>>{};

  String _lang(Response<dynamic> r) =>
      r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';

  Future<Map<String, dynamic>?> _branch(int id) =>
      _branches.putIfAbsent(id, () async {
        try {
          final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
          return r.data;
        } on DioException {
          _branches.remove(id); // Retry next time.
          return null;
        }
      });

  @override
  Future<List<Appointment>> list(AppointmentsTab tab) async {
    _branches.clear();
    final raw = <Map<String, dynamic>>[];
    var lang = 'ar';
    var page = 1;
    var last = 1;

    do {
      final r = await _dio.get<Map<String, dynamic>>(
        '/appointments',
        queryParameters: {'group': tab.name, 'page': page},
      );
      final d = r.data ?? const {};
      lang = _lang(r);
      raw.addAll((d['data'] as List? ?? const []).cast<Map<String, dynamic>>());
      last = d['last_page'] as int? ?? 1;
      page++;
    } while (page <= last && page <= 10);

    final items = await Future.wait(raw.map((a) => _map(a, lang)));
    items.sort(
      (a, b) => tab == AppointmentsTab.upcoming
          ? a.dateTime.compareTo(b.dateTime)
          : b.dateTime.compareTo(a.dateTime),
    );
    return items;
  }

  @override
  Future<Appointment> byNumber(int number) async {
    final r = await _dio.get<Map<String, dynamic>>('/appointments/$number');
    return _map(r.data!, _lang(r));
  }

  @override
  Future<void> cancel(int number) async {
    await _dio.post<void>('/appointments/$number/cancel');
  }

  @override
  Future<Appointment> book() => _mock.book();

  @override
  Future<Appointment> bookEmergency() => _mock.bookEmergency();

  Future<Appointment> _map(Map<String, dynamic> a, String lang) async {
    final branch = await _branch(a['branchId'] as int);
    final profile = branch?['profile'] as Map?;
    final clinic = branch?['clinicName']?[lang] as String? ?? '';
    final branchName = profile?['name']?[lang] as String? ?? '';

    final doctor = (branch?['doctors'] as List? ?? const [])
        .cast<Map>()
        .where((d) => d['id'] == a['doctorId'])
        .firstOrNull;
    // Assumes specialityId matches a department id of the branch.
    final dept = (profile?['departments'] as List? ?? const [])
        .cast<Map>()
        .where((d) => d['id'] == a['specialityId'])
        .firstOrNull;

    final cancellation = a['cancellation'] as Map?;

    return Appointment(
      number: a['id'] as int,
      dateTime: DateTime.parse('${a['day']}T${a['time']}:00'),
      clinicLabel: branchName.isEmpty ? clinic : '$clinic – $branchName',
      doctorName: doctor?['name']?[lang] as String?,
      specialty: dept?['name']?[lang] as String?,
      patientName: a['patient']?['name']?[lang] as String? ?? '',
      status: switch (a['status']) {
        'attended' => AppointmentStatus.attended,
        'not_attended' => AppointmentStatus.noShow,
        'cancelled' => AppointmentStatus.cancelled,
        _ => AppointmentStatus.confirmed,
      },
      cancelledBy: switch (cancellation?['by']) {
        'clinic' => CancelledBy.clinic,
        'patient' => CancelledBy.you,
        'account_deleted' => CancelledBy.accountDeletion,
        _ => null,
      },
      cancelReason: cancellation?['reason'] as String?,
    );
  }
}