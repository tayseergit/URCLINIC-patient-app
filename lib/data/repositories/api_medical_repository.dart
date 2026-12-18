import 'package:dio/dio.dart';

import '../models/medical_report.dart';
import 'medical_repository.dart';

/// Medical reports from the API (`/medical-file` and `/medical-reports`).
/// A report belongs to the patient, not to an appointment.
class ApiMedicalRepository implements MedicalRepository {
  ApiMedicalRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<MedicalReport>> reports({String? dependantId}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/medical-file',
      queryParameters: {'dependantId': ?dependantId},
    );
    return [
      for (final e in r.data?['reports'] as List? ?? const [])
        _report(e as Map<String, dynamic>),
    ];
  }

  @override
  Future<MedicalReport> uploadReport(
    PickedReport file, {
    String? dependantId,
  }) async {
    final (type, subtype) = file.contentType!;
    final form = FormData.fromMap({
      'name': file.uploadName,
      'report': MultipartFile.fromBytes(
        await file.readBytes(),
        filename: file.uploadName,
        contentType: DioMediaType(type, subtype),
      ),
      'dependantId': ?dependantId,
    });
    final r = await _dio.post<Map<String, dynamic>>(
      '/medical-reports',
      data: form,
    );
    return _report(r.data!);
  }

  @override
  Future<void> deleteReport(String id) =>
      _dio.delete<void>('/medical-reports/$id');

  static MedicalReport _report(Map<String, dynamic> r) =>
      MedicalReport(id: '${r['id']}', name: r['name'] as String? ?? '');
}
