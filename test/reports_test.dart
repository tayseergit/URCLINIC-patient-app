import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/datasources/report_picker.dart';
import 'package:urclinic_patient_app/data/models/medical_report.dart';
import 'package:urclinic_patient_app/data/repositories/api_medical_repository.dart';
import 'package:urclinic_patient_app/data/repositories/medical_repository.dart';
import 'package:urclinic_patient_app/features/reports/cubit/reports_cubit.dart';

import 'support/fake_api.dart';

PickedReport _file(String name, {int size = 1024}) => PickedReport(
  name: name,
  sizeBytes: size,
  readBytes: () async => Uint8List.fromList([1, 2, 3]),
);

/// Answers each pick from a queue: a file, null (cancelled) or an exception.
class _Picker implements ReportPicker {
  _Picker(this.answers);

  final List<Object?> answers;
  final sources = <ReportSource>[];

  @override
  Future<PickedReport?> pick(ReportSource source) async {
    sources.add(source);
    final a = answers.removeAt(0);
    if (a is Exception) throw a;
    return a as PickedReport?;
  }
}

const _listed = {
  'answers': <Object>[],
  'reports': [
    {'id': 5, 'name': 'xray.pdf'},
  ],
};

FakeApi _api({bool upload = true}) => FakeApi({
  'GET /medical-file': const FakeReply(_listed),
  if (upload)
    'POST /medical-reports': const FakeReply({
      'id': 9,
      'name': 'scan.png',
    }, status: 201),
  'DELETE /medical-reports/5': const FakeReply(null, status: 204),
});

ReportsCubit _cubit(FakeApi api, _Picker picker, {String? dependantId}) =>
    ReportsCubit(
      ApiMedicalRepository(api.dio()),
      picker,
      dependantId: dependantId,
    );

Future<void> _settled(ReportsCubit c) async {
  for (var i = 0; i < 30; i++) {
    final s = c.state;
    if (s.status != ReportsStatus.loading && !s.isUploading) return;
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('ApiMedicalRepository', () {
    test('lists the reports of the patient', () async {
      final api = _api();
      final repo = ApiMedicalRepository(api.dio());
      final list = await repo.reports();
      expect(list.single.name, 'xray.pdf');
      expect(list.single.id, '5');
      expect(api.to('GET /medical-file').single.queryParameters, isEmpty);
    });

    test('a dependant is asked with dependantId', () async {
      final api = _api();
      await ApiMedicalRepository(api.dio()).reports(dependantId: '9');
      expect(api.to('GET /medical-file').single.queryParameters, {
        'dependantId': '9',
      });
    });

    test('upload: multipart with name, report file and dependantId', () async {
      final api = _api();
      final r = await ApiMedicalRepository(api.dio())
          .uploadReport(_file('scan.png'), dependantId: '9');
      expect(r.id, '9');
      final form = api.to('POST /medical-reports').single.data as FormData;
      expect(Map.fromEntries(form.fields), {
        'name': 'scan.png',
        'dependantId': '9',
      });
      final file = form.files.single;
      expect(file.key, 'report');
      expect(file.value.filename, 'scan.png');
      expect(file.value.contentType.toString(), 'image/png');
    });

    test('upload for the account holder sends no dependantId', () async {
      final api = _api();
      await ApiMedicalRepository(api.dio()).uploadReport(_file('a.pdf'));
      final form = api.to('POST /medical-reports').single.data as FormData;
      expect(form.fields.map((e) => e.key), ['name']);
      expect(form.files.single.value.contentType.toString(), 'application/pdf');
    });

    test('delete', () async {
      final api = _api();
      await ApiMedicalRepository(api.dio()).deleteReport('5');
      expect(api.to('DELETE /medical-reports/5'), hasLength(1));
    });
  });

  group('PickedReport', () {
    test('accepts pdf, jpg, jpeg, png up to 10 MiB, any letter case', () {
      for (final n in ['a.pdf', 'a.JPG', 'a.jpeg', 'b.PNG']) {
        expect(_file(n).issue, isNull, reason: n);
      }
      expect(_file('a.pdf', size: PickedReport.maxBytes).issue, isNull);
    });

    test('rejects a big file and another format', () {
      expect(
        _file('a.pdf', size: PickedReport.maxBytes + 1).issue,
        ReportIssue.tooLarge,
      );
      expect(_file('a.docx').issue, ReportIssue.unsupportedType);
      expect(_file('noextension').issue, ReportIssue.unsupportedType);
    });

    test('a name over 200 characters is cut, keeping the extension', () {
      final name = '${'a' * 250}.pdf';
      final up = _file(name).uploadName;
      expect(up.length, PickedReport.maxNameLength);
      expect(up.endsWith('.pdf'), isTrue);
      expect(_file('short.pdf').uploadName, 'short.pdf');
    });
  });

  group('ReportsCubit', () {
    test('loads the existing reports', () async {
      final c = _cubit(_api(), _Picker([]));
      expect(c.state.status, ReportsStatus.loading);
      await _settled(c);
      expect(c.state.status, ReportsStatus.ready);
      expect(c.state.reports.map((r) => r.name), ['xray.pdf']);
    });

    test('a picked file is uploaded at once, named after the file', () async {
      final api = _api();
      final picker = _Picker([_file('scan.png')]);
      final c = _cubit(api, picker, dependantId: '9');
      await _settled(c);

      await c.pick(ReportSource.photos);
      expect(picker.sources, [ReportSource.photos]);
      expect(c.state.isUploading, isFalse);
      expect(c.state.reports.map((r) => r.name), ['xray.pdf', 'scan.png']);
      expect(c.state.problem, isNull);
      expect(api.to('POST /medical-reports'), hasLength(1));
    });

    test('cancelling the picker uploads nothing', () async {
      final api = _api();
      final c = _cubit(api, _Picker([null]));
      await _settled(c);
      await c.pick(ReportSource.files);
      expect(api.to('POST /medical-reports'), isEmpty);
      expect(c.state.problem, isNull);
    });

    test('a file over 10 MB is refused before any upload', () async {
      final api = _api();
      final c = _cubit(
        api,
        _Picker([_file('big.pdf', size: PickedReport.maxBytes + 1)]),
      );
      await _settled(c);
      await c.pick(ReportSource.files);
      expect(c.state.problem, ReportsProblem.tooLarge);
      expect(api.to('POST /medical-reports'), isEmpty);
    });

    test('another format is refused before any upload', () async {
      final api = _api();
      final c = _cubit(api, _Picker([_file('notes.docx')]));
      await _settled(c);
      await c.pick(ReportSource.files);
      expect(c.state.problem, ReportsProblem.unsupportedType);
      expect(api.to('POST /medical-reports'), isEmpty);
    });

    test('a refused camera permission is its own problem', () async {
      final c = _cubit(_api(), _Picker([const ReportPermissionDenied()]));
      await _settled(c);
      await c.pick(ReportSource.camera);
      expect(c.state.problem, ReportsProblem.permissionDenied);
    });

    test('the next pick clears the previous problem', () async {
      final c = _cubit(_api(), _Picker([_file('x.docx'), _file('scan.png')]));
      await _settled(c);
      await c.pick(ReportSource.files);
      expect(c.state.problem, isNotNull);
      await c.pick(ReportSource.files);
      expect(c.state.problem, isNull);
    });

    test('a failed upload keeps the list and explains why', () async {
      final api = _api(upload: false);
      final c = _cubit(api, _Picker([_file('scan.png')]));
      await _settled(c);
      await c.pick(ReportSource.photos);
      expect(c.state.problem, ReportsProblem.failed);
      expect(c.state.failure, isNotNull);
      expect(c.state.isUploading, isFalse);
      expect(c.state.reports, hasLength(1));
    });

    test('delete removes the report', () async {
      final c = _cubit(_api(), _Picker([]));
      await _settled(c);
      await c.delete('5');
      expect(c.state.reports, isEmpty);
      expect(c.state.deleting, isEmpty);
    });

    test('a failed delete keeps the report', () async {
      final api = _api()..routes.remove('DELETE /medical-reports/5');
      final c = _cubit(api, _Picker([]));
      await _settled(c);
      await c.delete('5');
      expect(c.state.reports, hasLength(1));
      expect(c.state.problem, ReportsProblem.failed);
      expect(c.state.deleting, isEmpty);
    });

    test('the list failing is a full failure, retry works', () async {
      final api = FakeApi({});
      final c = _cubit(api, _Picker([]));
      await _settled(c);
      expect(c.state.status, ReportsStatus.failure);
      api.routes['GET /medical-file'] = const FakeReply(_listed);
      await c.load();
      expect(c.state.status, ReportsStatus.ready);
    });
  });

  test('the mock keeps one list per patient', () async {
    final repo = MockMedicalRepository();
    await repo.uploadReport(_file('me.pdf'));
    await repo.uploadReport(_file('kid.pdf'), dependantId: '9');
    expect((await repo.reports()).map((r) => r.name), ['me.pdf']);
    expect((await repo.reports(dependantId: '9')).map((r) => r.name), [
      'kid.pdf',
    ]);
  });
}
