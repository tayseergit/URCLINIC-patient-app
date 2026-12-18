import 'package:dio/dio.dart';

import '../models/appointment.dart';
import '../models/booking.dart';
import '../utils/server_text.dart';
import 'appointment_repository.dart';

/// Appointments from the API. The API returns only branchId / doctorId,
/// so clinic and doctor names come from GET /branches/{id} (cached per list call).
class ApiAppointmentRepository implements AppointmentRepository {
  ApiAppointmentRepository(this._dio);

  final Dio _dio;

  final _branches = <int, Future<Map<String, dynamic>?>>{};

  // Loaded data kept in both languages so a language switch re-maps it
  // without a new request.
  final _resolved = <int, Map<String, dynamic>?>{};
  final _rawByTab = <AppointmentsTab, List<Map<String, dynamic>>>{};

  String _lang(Response<dynamic> r) =>
      r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';

  Future<Map<String, dynamic>?> _branch(int id) =>
      _branches.putIfAbsent(id, () async {
        try {
          final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
          _resolved[id] = r.data;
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
    _rawByTab[tab] = raw;
    return _sorted(items, tab);
  }

  @override
  List<Appointment>? localized(AppointmentsTab tab, String lang) {
    final raw = _rawByTab[tab];
    if (raw == null) return null;
    return _sorted([
      for (final a in raw) _build(a, _resolved[a['branchId'] as int], lang),
    ], tab);
  }

  List<Appointment> _sorted(List<Appointment> items, AppointmentsTab tab) {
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

  /// POST /appointments. The same [BookingRequest.idempotencyKey] and body
  /// can be sent again after a failure without booking twice.
  @override
  Future<int> book(BookingRequest request) async {
    final at = request.dateTime;
    String two(int n) => n.toString().padLeft(2, '0');
    final r = await _dio.post<Map<String, dynamic>>(
      '/appointments',
      data: {
        'branchId': int.parse(request.clinicId),
        'doctorId': int.parse(request.doctorId),
        'day': '${at.year}-${two(at.month)}-${two(at.day)}',
        'time': '${two(at.hour)}:${two(at.minute)}',
        'specialityId': ?int.tryParse(request.departmentId ?? ''),
        'dependantId': ?int.tryParse(request.dependantId ?? ''),
      },
      options: Options(headers: {'Idempotency-Key': request.idempotencyKey}),
    );
    return r.data!['id'] as int;
  }

  /// POST /branches/{id}/emergency: 201 = created, 200 = a request was
  /// already open. The server sends no time, so it is the phone's clock.
  @override
  Future<EmergencyReceipt> bookEmergency({
    required String clinicId,
    String? dependantId,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/branches/$clinicId/emergency',
      data: {'dependantId': ?int.tryParse(dependantId ?? '')},
    );
    return EmergencyReceipt(
      number: r.data!['id'] as int,
      createdAt: DateTime.now(),
      alreadyRequested: r.statusCode == 200,
    );
  }

  static String? _nullIfEmpty(String v) => v.isEmpty ? null : v;

  Future<Appointment> _map(Map<String, dynamic> a, String lang) async =>
      _build(a, await _branch(a['branchId'] as int), lang);

  Appointment _build(
    Map<String, dynamic> a,
    Map<String, dynamic>? branch,
    String lang,
  ) {
    final profile = branch?['profile'] as Map?;
    final clinic = serverText(branch?['clinicName'], lang);
    final branchName = serverText(profile?['name'], lang);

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
      doctorName: _nullIfEmpty(serverText(doctor?['name'], lang)),
      specialty: _nullIfEmpty(serverText(dept?['name'], lang)),
      patientName: serverText(a['patient']?['name'], lang),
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
