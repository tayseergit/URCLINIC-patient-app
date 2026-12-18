import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';

enum EmergencySummaryStatus { idle, submitting, success, failure }

class EmergencySummaryState extends Equatable {
  const EmergencySummaryState({
    this.status = EmergencySummaryStatus.idle,
    this.receipt,
    this.failure,
  });

  final EmergencySummaryStatus status;
  final EmergencyReceipt? receipt;
  final Failure? failure;

  bool get isSubmitting => status == EmergencySummaryStatus.submitting;

  /// The server refused (409): emergency is switched off for the branch, so
  /// nothing was created.
  bool get unavailable => failure?.status == 409;

  @override
  List<Object?> get props => [status, receipt, failure];
}

/// F2 summary: "تأكيد الحجز" creates the emergency request. The server hands
/// back the request that is already open instead of creating a second one,
/// so pressing again after a failure is safe.
class EmergencySummaryCubit extends Cubit<EmergencySummaryState> {
  EmergencySummaryCubit(this._repo, this._draft)
    : super(const EmergencySummaryState());

  final AppointmentRepository _repo;
  final EmergencyDraft _draft;

  Future<void> confirm() async {
    if (state.isSubmitting || state.status == EmergencySummaryStatus.success) {
      return;
    }
    emit(
      const EmergencySummaryState(status: EmergencySummaryStatus.submitting),
    );
    try {
      final receipt = await _repo.bookEmergency(
        clinicId: _draft.clinic.id,
        dependantId: _draft.dependant?.id,
      );
      if (isClosed) return;
      emit(
        EmergencySummaryState(
          status: EmergencySummaryStatus.success,
          receipt: receipt,
        ),
      );
    } catch (e, s) {
      developer.log('Emergency booking failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        EmergencySummaryState(
          status: EmergencySummaryStatus.failure,
          failure: e is DioException
              ? Failure.fromDio(e)
              : const Failure(code: 'unknown'),
        ),
      );
    }
  }
}
