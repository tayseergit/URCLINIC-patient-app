import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/booking.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/doctor.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/profile_repository.dart';

enum SlotPeriod { morning, evening }

class BookingState extends Equatable {
  const BookingState({
    this.doctor,
    this.clinic,
    this.patientName = '',
    this.days = const [],
    this.selectedDay,
    this.slots = const [],
    this.period = SlotPeriod.morning,
    this.selectedSlot,
    this.forDependant = false,
    this.dependants = const [],
    this.selectedDependant,
    this.history = '',
    this.reportFile,
    this.permissionDenied = false,
  });

  final Doctor? doctor;
  final Clinic? clinic;
  final String patientName;
  final List<DateTime> days;
  final DateTime? selectedDay;
  final List<TimeSlot> slots;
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
    Doctor? doctor,
    Clinic? clinic,
    String? patientName,
    List<DateTime>? days,
    DateTime? selectedDay,
    List<TimeSlot>? slots,
    SlotPeriod? period,
    TimeSlot? Function()? selectedSlot,
    bool? forDependant,
    List<Dependant>? dependants,
    Dependant? selectedDependant,
    String? history,
    String? Function()? reportFile,
    bool? permissionDenied,
  }) =>
      BookingState(
        doctor: doctor ?? this.doctor,
        clinic: clinic ?? this.clinic,
        patientName: patientName ?? this.patientName,
        days: days ?? this.days,
        selectedDay: selectedDay ?? this.selectedDay,
        slots: slots ?? this.slots,
        period: period ?? this.period,
        selectedSlot: selectedSlot != null ? selectedSlot() : this.selectedSlot,
        forDependant: forDependant ?? this.forDependant,
        dependants: dependants ?? this.dependants,
        selectedDependant: selectedDependant ?? this.selectedDependant,
        history: history ?? this.history,
        reportFile: reportFile != null ? reportFile() : this.reportFile,
        permissionDenied: permissionDenied ?? this.permissionDenied,
      );

  @override
  List<Object?> get props => [
        doctor,
        clinic,
        selectedDay,
        slots,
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
  BookingCubit(this._clinics, this._profile, {required this.doctorId})
      : super(const BookingState()) {
    _load();
  }

  final ClinicRepository _clinics;
  final ProfileRepository _profile;
  final String doctorId;

  /// Mock file attached by any picker source (demo: "xray-report.pdf").
  static const mockReport = 'xray-report.pdf';

  Future<void> _load() async {
    final doctor = await _clinics.doctor(doctorId);
    final days = await _clinics.bookingDays(doctorId);
    // Demo opens on "الأحد ٦ ديسمبر".
    final day = days.length > 2 ? days[2] : days.first;
    final user = await _profile.profile();
    final dependants = await _profile.dependants();
    emit(
      state.copyWith(
        doctor: doctor,
        clinic: await _clinics.clinic('c1'),
        patientName: user.displayName,
        days: days,
        selectedDay: day,
        slots: await _clinics.slots(doctorId, day),
        dependants: dependants,
        selectedDependant: dependants.isEmpty ? null : dependants.first,
      ),
    );
  }

  Future<void> selectDay(DateTime d) async {
    emit(
      state.copyWith(
        selectedDay: d,
        slots: await _clinics.slots(doctorId, d),
        selectedSlot: () => null,
      ),
    );
  }

  void setPeriod(SlotPeriod p) => emit(state.copyWith(period: p));

  void selectSlot(TimeSlot s) {
    if (!s.booked) emit(state.copyWith(selectedSlot: () => s));
  }

  void setForDependant(bool v) => emit(state.copyWith(forDependant: v));
  void selectDependant(Dependant d) =>
      emit(state.copyWith(selectedDependant: d));
  void setHistory(String v) => emit(state.copyWith(history: v));

  void attachReport() => emit(
        state.copyWith(reportFile: () => mockReport, permissionDenied: false),
      );
  void removeReport() => emit(state.copyWith(reportFile: () => null));
  void denyPermission() => emit(state.copyWith(permissionDenied: true));

  BookingDraft draft({required String department}) {
    final s = state;
    final slot = s.selectedSlot!.time;
    final day = s.selectedDay!;
    return BookingDraft(
      doctor: s.doctor!,
      clinic: s.clinic!,
      department: department,
      dateTime: DateTime(day.year, day.month, day.day, slot.hour, slot.minute),
      patientName: s.patientName,
      dependant: s.forDependant ? s.selectedDependant : null,
      medicalHistory: s.history,
      reportFile: s.reportFile,
    );
  }
}
