import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/doctor.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import 'booking_calendar.dart';

enum SlotPeriod { morning, evening }

/// First load of the form (doctor, clinic, account, dependants).
enum BookingStatus { loading, ready, failure }

/// The times of the chosen day.
enum SlotsStatus {
  /// Nothing to load: no day chosen, a leave day or a day with no times.
  idle,
  loading,
  ready,
  failure,
}

class BookingState extends Equatable {
  const BookingState({
    this.status = BookingStatus.loading,
    this.offline = false,
    this.doctor,
    this.clinic,
    this.patientName = '',
    this.days = const [],
    this.selectedDay,
    this.slots = const [],
    this.slotsStatus = SlotsStatus.idle,
    this.slotsOffline = false,
    this.period = SlotPeriod.morning,
    this.selectedSlot,
    this.forDependant = false,
    this.dependants = const [],
    this.selectedDependant,
    this.history = '',
    this.reportFile,
    this.permissionDenied = false,
  });

  final BookingStatus status;

  /// [BookingStatus.failure] caused by no internet connection.
  final bool offline;
  final Doctor? doctor;
  final Clinic? clinic;
  final String patientName;

  /// The whole strip: from the Friday before today to the end of the window.
  final List<BookingDay> days;
  final BookingDay? selectedDay;
  final List<TimeSlot> slots;
  final SlotsStatus slotsStatus;

  /// [SlotsStatus.failure] caused by no internet connection.
  final bool slotsOffline;
  final SlotPeriod period;
  final TimeSlot? selectedSlot;
  final bool forDependant;
  final List<Dependant> dependants;
  final Dependant? selectedDependant;
  final String history;
  final String? reportFile;

  /// X3-Denied: camera permission refused.
  final bool permissionDenied;

  List<TimeSlot> get periodSlots => slots
      .where((s) => s.isMorning == (period == SlotPeriod.morning))
      .toList();

  bool get canContinue =>
      selectedSlot != null && (!forDependant || selectedDependant != null);

  BookingState copyWith({
    BookingStatus? status,
    bool? offline,
    Doctor? doctor,
    Clinic? clinic,
    String? patientName,
    List<BookingDay>? days,
    BookingDay? selectedDay,
    List<TimeSlot>? slots,
    SlotsStatus? slotsStatus,
    bool? slotsOffline,
    SlotPeriod? period,
    TimeSlot? Function()? selectedSlot,
    bool? forDependant,
    List<Dependant>? dependants,
    Dependant? Function()? selectedDependant,
    String? history,
    String? Function()? reportFile,
    bool? permissionDenied,
  }) => BookingState(
    status: status ?? this.status,
    offline: offline ?? this.offline,
    doctor: doctor ?? this.doctor,
    clinic: clinic ?? this.clinic,
    patientName: patientName ?? this.patientName,
    days: days ?? this.days,
    selectedDay: selectedDay ?? this.selectedDay,
    slots: slots ?? this.slots,
    slotsStatus: slotsStatus ?? this.slotsStatus,
    slotsOffline: slotsOffline ?? this.slotsOffline,
    period: period ?? this.period,
    selectedSlot: selectedSlot != null ? selectedSlot() : this.selectedSlot,
    forDependant: forDependant ?? this.forDependant,
    dependants: dependants ?? this.dependants,
    selectedDependant: selectedDependant != null
        ? selectedDependant()
        : this.selectedDependant,
    history: history ?? this.history,
    reportFile: reportFile != null ? reportFile() : this.reportFile,
    permissionDenied: permissionDenied ?? this.permissionDenied,
  );

  @override
  List<Object?> get props => [
    status,
    offline,
    doctor,
    clinic,
    patientName,
    days,
    selectedDay,
    slots,
    slotsStatus,
    slotsOffline,
    period,
    selectedSlot,
    forDependant,
    dependants,
    selectedDependant,
    history,
    reportFile,
    permissionDenied,
  ];
}

/// E3 booking form (E3-Day / E3-Time / E3-Dependants, X2 / X3).
class BookingCubit extends Cubit<BookingState> {
  BookingCubit(
    this._clinics,
    this._profile, {
    required this.clinicId,
    required this.doctorId,
    this.departmentId,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const BookingState()) {
    load();
  }

  final ClinicRepository _clinics;
  final ProfileRepository _profile;
  final String clinicId;
  final String doctorId;

  /// Server id of the department the doctor was chosen from.
  final String? departmentId;
  final DateTime Function() _now;

  /// Mock file attached by any picker source (demo: "xray-report.pdf").
  static const mockReport = 'xray-report.pdf';

  Future<void> load() async {
    emit(const BookingState());
    try {
      final doctor = await _clinics.doctor(clinicId: clinicId, id: doctorId);
      final clinic = await _clinics.clinic(clinicId, refresh: false);
      final user = await _profile.profile();
      final dependants = await _profile.dependants();
      if (isClosed) return;

      final calendar = BookingCalendar(now: _now(), schedule: doctor.schedule);
      emit(
        BookingState(
          status: BookingStatus.ready,
          doctor: doctor,
          clinic: clinic,
          patientName: user.displayName,
          days: calendar.days,
          dependants: dependants,
          selectedDependant: dependants.isEmpty ? null : dependants.first,
        ),
      );
      final first = calendar.firstBookable;
      if (first != null) await selectDay(first.date);
    } catch (e, s) {
      developer.log('Booking load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        BookingState(status: BookingStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// After a patient was added from the form: refreshes the list and picks
  /// the new one (the last in the list).
  Future<void> reloadDependants() async {
    try {
      final dependants = await _profile.dependants();
      if (isClosed) return;
      emit(
        state.copyWith(
          dependants: dependants,
          selectedDependant: () => dependants.isEmpty ? null : dependants.last,
        ),
      );
    } catch (e, s) {
      developer.log('Dependants reload failed', error: e, stackTrace: s);
    }
  }

  /// Chooses [date] and loads its times. Leave days and days that cannot be
  /// chosen are ignored; a day with no weekly times loads nothing.
  Future<void> selectDay(DateTime date) async {
    final day = state.days.where((d) => d.date == _dateOnly(date)).firstOrNull;
    if (day == null || !day.isSelectable) return;

    final needsRequest = day.isOpen && day.hasTimes;
    emit(
      state.copyWith(
        selectedDay: day,
        slots: const [],
        slotsStatus: needsRequest ? SlotsStatus.loading : SlotsStatus.idle,
        slotsOffline: false,
        selectedSlot: () => null,
      ),
    );
    if (needsRequest) await _loadSlots(day);
  }

  /// Loads the chosen day's times again (after one of them was taken).
  Future<void> reloadSelectedDay() async {
    final day = state.selectedDay;
    if (day != null) await selectDay(day.date);
  }

  /// "إعادة المحاولة" after the times failed to load.
  Future<void> retrySlots() async {
    final day = state.selectedDay;
    if (day == null) return;
    emit(state.copyWith(slotsStatus: SlotsStatus.loading, slotsOffline: false));
    await _loadSlots(day);
  }

  Future<void> _loadSlots(BookingDay day) async {
    try {
      final all = await _clinics.slots(
        clinicId: clinicId,
        doctorId: doctorId,
        day: day.date,
      );
      // Ignore a late answer if another day was chosen meanwhile.
      if (isClosed || state.selectedDay != day) return;

      final now = _now();
      final slots = [
        for (final s in all)
          if (!s.time.isBefore(now)) s,
      ];
      emit(
        state.copyWith(
          slots: slots,
          slotsStatus: SlotsStatus.ready,
          period: _firstPeriodWithSlots(slots) ?? state.period,
        ),
      );
    } catch (e, s) {
      developer.log('Slots load failed', error: e, stackTrace: s);
      if (isClosed || state.selectedDay != day) return;
      emit(
        state.copyWith(
          slotsStatus: SlotsStatus.failure,
          slotsOffline: isNetworkError(e),
        ),
      );
    }
  }

  /// Morning unless it is empty and the evening is not.
  static SlotPeriod? _firstPeriodWithSlots(List<TimeSlot> slots) {
    if (slots.isEmpty) return null;
    return slots.any((s) => s.isMorning)
        ? SlotPeriod.morning
        : SlotPeriod.evening;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void setPeriod(SlotPeriod p) => emit(state.copyWith(period: p));

  void selectSlot(TimeSlot s) {
    if (!s.booked) emit(state.copyWith(selectedSlot: () => s));
  }

  void setForDependant(bool v) => emit(state.copyWith(forDependant: v));
  void selectDependant(Dependant d) =>
      emit(state.copyWith(selectedDependant: () => d));
  void setHistory(String v) => emit(state.copyWith(history: v));

  void attachReport() => emit(
    state.copyWith(reportFile: () => mockReport, permissionDenied: false),
  );
  void removeReport() => emit(state.copyWith(reportFile: () => null));
  void denyPermission() => emit(state.copyWith(permissionDenied: true));

  BookingDraft draft({required String department}) {
    final s = state;
    final slot = s.selectedSlot!.time;
    final day = s.selectedDay!.date;
    return BookingDraft(
      doctor: s.doctor!,
      clinic: s.clinic!,
      department: department,
      departmentId: departmentId,
      dateTime: DateTime(day.year, day.month, day.day, slot.hour, slot.minute),
      patientName: s.patientName,
      dependant: s.forDependant ? s.selectedDependant : null,
      medicalHistory: s.history,
      reportFile: s.reportFile,
    );
  }
}
