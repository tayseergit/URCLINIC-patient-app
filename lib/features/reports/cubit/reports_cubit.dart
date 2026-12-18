import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/datasources/report_picker.dart';
import '../../../data/models/medical_report.dart';
import '../../../data/repositories/medical_repository.dart';

enum ReportsStatus { loading, ready, failure }

/// Why the last pick, upload or delete did not work.
enum ReportsProblem { tooLarge, unsupportedType, permissionDenied, failed }

class ReportsState extends Equatable {
  const ReportsState({
    this.status = ReportsStatus.loading,
    this.offline = false,
    this.reports = const [],
    this.uploadingName,
    this.deleting = const {},
    this.problem,
    this.failure,
  });

  final ReportsStatus status;

  /// [ReportsStatus.failure] caused by no internet connection.
  final bool offline;
  final List<MedicalReport> reports;

  /// Name of the file being uploaded right now, if any.
  final String? uploadingName;

  /// Ids of the reports being deleted.
  final Set<String> deleting;

  /// Set until the next action. [failure] explains [ReportsProblem.failed].
  final ReportsProblem? problem;
  final Failure? failure;

  bool get isUploading => uploadingName != null;

  /// Problem and failure are replaced on every call: null clears them.
  ReportsState copyWith({
    ReportsStatus? status,
    bool? offline,
    List<MedicalReport>? reports,
    String? Function()? uploadingName,
    Set<String>? deleting,
    ReportsProblem? problem,
    Failure? failure,
  }) => ReportsState(
    status: status ?? this.status,
    offline: offline ?? this.offline,
    reports: reports ?? this.reports,
    uploadingName: uploadingName != null ? uploadingName() : this.uploadingName,
    deleting: deleting ?? this.deleting,
    problem: problem,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    offline,
    reports,
    uploadingName,
    deleting,
    problem,
    failure,
  ];
}

/// The medical reports of one patient: the account holder ([dependantId]
/// null) or a dependant. A picked file is uploaded at once, named after the
/// file; a report belongs to the patient, not to an appointment.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(this._repo, this._picker, {this.dependantId})
    : super(const ReportsState()) {
    load();
  }

  final MedicalRepository _repo;
  final ReportPicker _picker;
  final String? dependantId;

  Future<void> load() async {
    emit(const ReportsState());
    try {
      final reports = await _repo.reports(dependantId: dependantId);
      if (isClosed) return;
      emit(ReportsState(status: ReportsStatus.ready, reports: reports));
    } catch (e, s) {
      developer.log('Reports load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        ReportsState(status: ReportsStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// Picks a file from [source], checks it and uploads it.
  Future<void> pick(ReportSource source) async {
    if (state.isUploading) return;
    emit(state.copyWith());

    final PickedReport? file;
    try {
      file = await _picker.pick(source);
    } on ReportPermissionDenied {
      emit(state.copyWith(problem: ReportsProblem.permissionDenied));
      return;
    } catch (e, s) {
      developer.log('Report pick failed', error: e, stackTrace: s);
      emit(state.copyWith(problem: ReportsProblem.failed));
      return;
    }
    if (file == null || isClosed) return; // The user cancelled.

    final issue = file.issue;
    if (issue != null) {
      emit(
        state.copyWith(
          problem: issue == ReportIssue.tooLarge
              ? ReportsProblem.tooLarge
              : ReportsProblem.unsupportedType,
        ),
      );
      return;
    }
    await _upload(file);
  }

  Future<void> _upload(PickedReport file) async {
    emit(state.copyWith(uploadingName: () => file.uploadName));
    try {
      final report = await _repo.uploadReport(file, dependantId: dependantId);
      if (isClosed) return;
      emit(
        state.copyWith(
          reports: [...state.reports, report],
          uploadingName: () => null,
        ),
      );
    } catch (e, s) {
      developer.log('Report upload failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(_failed(e));
    }
  }

  Future<void> delete(String id) async {
    if (state.deleting.contains(id)) return;
    emit(state.copyWith(deleting: {...state.deleting, id}));
    try {
      await _repo.deleteReport(id);
      if (isClosed) return;
      emit(
        state.copyWith(
          reports: [
            for (final r in state.reports)
              if (r.id != id) r,
          ],
          deleting: {...state.deleting}..remove(id),
        ),
      );
    } catch (e, s) {
      developer.log('Report delete failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(_failed(e, deletedId: id));
    }
  }

  ReportsState _failed(Object e, {String? deletedId}) => state.copyWith(
    uploadingName: () => null,
    deleting: {...state.deleting}..remove(deletedId),
    problem: ReportsProblem.failed,
    failure: e is DioException
        ? Failure.fromDio(e)
        : const Failure(code: 'unknown'),
  );
}
