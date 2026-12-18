import '../models/medical_report.dart';

/// The medical file of a patient: the account holder (no id) or a dependant.
abstract interface class MedicalRepository {
  /// The reports already uploaded for the patient.
  Future<List<MedicalReport>> reports({String? dependantId});

  /// Uploads [file] to the patient's medical file, named after the file.
  Future<MedicalReport> uploadReport(PickedReport file, {String? dependantId});

  Future<void> deleteReport(String id);
}

/// In memory for the session, one list per patient.
class MockMedicalRepository implements MedicalRepository {
  final _reports = <String?, List<MedicalReport>>{};
  var _nextId = 1;

  @override
  Future<List<MedicalReport>> reports({String? dependantId}) async =>
      List.unmodifiable(_reports[dependantId] ?? const <MedicalReport>[]);

  @override
  Future<MedicalReport> uploadReport(
    PickedReport file, {
    String? dependantId,
  }) async {
    final report = MedicalReport(id: '${_nextId++}', name: file.uploadName);
    _reports[dependantId] = [...?_reports[dependantId], report];
    return report;
  }

  @override
  Future<void> deleteReport(String id) async {
    for (final list in _reports.values) {
      list.removeWhere((r) => r.id == id);
    }
  }
}
