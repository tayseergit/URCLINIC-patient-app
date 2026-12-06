import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';

class AppointmentsState extends Equatable {
  const AppointmentsState({
    this.tab = AppointmentsTab.upcoming,
    this.items = const [],
  });

  final AppointmentsTab tab;
  final List<Appointment> items;

  @override
  List<Object?> get props => [tab, items];
}

/// G1 "مواعيدي" tabs + G2 cancel.
class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit(
    this._repo, {
    AppointmentsTab tab = AppointmentsTab.upcoming,
  }) : super(AppointmentsState(tab: tab)) {
    selectTab(tab);
  }

  final AppointmentRepository _repo;

  Future<void> selectTab(AppointmentsTab tab) async {
    final items = await _repo.list(tab);
    if (!isClosed) emit(AppointmentsState(tab: tab, items: items));
  }

  Future<void> cancel(int number) async {
    await _repo.cancel(number);
    await selectTab(state.tab);
  }
}
