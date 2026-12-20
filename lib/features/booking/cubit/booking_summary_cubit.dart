import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/idempotency_key.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';

enum BookingSummaryStatus {
  idle,
  submitting,

  /// Booked: [BookingSummaryState.number] is the appointment number.
  success,

  /// Failed: [BookingSummaryState.failure] says why.
  failure,
}

class BookingSummaryState extends Equatable {
  const BookingSummaryState({
    this.status = BookingSummaryStatus.idle,
    this.number,
    this.failure,
  });

  final BookingSummaryStatus status;
  final int? number;
  final Failure? failure;

  bool get isSubmitting => status == BookingSummaryStatus.submitting;

  /// Someone else took the time: the form must show the times again.
  bool get slotTaken => failure?.code == 'slot_taken';

  @override
  List<Object?> get props => [status, number, failure];
}

/// E4 summary: "تأكيد الحجز" sends the booking once.
class BookingSummaryCubit extends Cubit<BookingSummaryState> {
  BookingSummaryCubit(this._repo, this._draft, {String? idempotencyKey})
    : _key = idempotencyKey ?? newIdempotencyKey(),
      super(const BookingSummaryState());

  final AppointmentRepository _repo;
  final BookingDraft _draft;

  /// One key per summary screen: tapping "تأكيد الحجز" again after a failure
  /// sends the same booking with the same key, so it can never be booked
  /// twice. A different time or patient opens a new summary, with a new key.
  final String _key;

  Future<void> confirm() async {
    if (state.isSubmitting || state.status == BookingSummaryStatus.success) {
      return;
    }
    emit(const BookingSummaryState(status: BookingSummaryStatus.submitting));
    try {
      final number = await _repo.book(
        BookingRequest(
          clinicId: _draft.clinic.id,
          doctorId: _draft.doctor.id,
          departmentId: _draft.departmentId,
          dependantId: _draft.dependant?.id,
          dateTime: _draft.dateTime,
          note: _draft.medicalHistory.isEmpty ? null : _draft.medicalHistory,
          idempotencyKey: _key,
        ),
      );
      if (isClosed) return;
      emit(
        BookingSummaryState(
          status: BookingSummaryStatus.success,
          number: number,
        ),
      );
    } catch (e, s) {
      developer.log('Booking failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        BookingSummaryState(
          status: BookingSummaryStatus.failure,
          failure: e is DioException
              ? Failure.fromDio(e)
              : const Failure(code: 'unknown'),
        ),
      );
    }
  }
}
