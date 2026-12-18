import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';

enum AppointmentsStatus { loading, ready, failure }

class AppointmentsState extends Equatable {
  const AppointmentsState({
    this.tab = AppointmentsTab.upcoming,
    this.items = const [],
    this.status = AppointmentsStatus.loading,
    this.offline = false,
  });

  final AppointmentsTab tab;
  final List<Appointment> items;
  final AppointmentsStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  @override
  List<Object?> get props => [tab, items, status, offline];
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
    emit(
      AppointmentsState(
        tab: tab,
        items: state.tab == tab ? state.items : const [],
      ),
    );
    try {
      final items = await _repo.list(tab);
      // Ignore a late answer if the tab changed meanwhile.
      if (isClosed || state.tab != tab) return;
      emit(
        AppointmentsState(
          tab: tab,
          items: items,
          status: AppointmentsStatus.ready,
        ),
      );
    } catch (e, s) {
      developer.log('Appointments load failed', error: e, stackTrace: s);
      if (!isClosed && state.tab == tab) {
        emit(
          AppointmentsState(
            tab: tab,
            status: AppointmentsStatus.failure,
            offline: isNetworkError(e),
          ),
        );
      }
    }
  }

  /// Language switch: shows the list already loaded in [lang], with no
  /// request. Nothing happens while the list is still loading.
  void relocalize(String lang) {
    if (state.status != AppointmentsStatus.ready) return;
    final items = _repo.localized(state.tab, lang);
    if (items == null) return;
    emit(
      AppointmentsState(
        tab: state.tab,
        items: items,
        status: AppointmentsStatus.ready,
      ),
    );
  }

  /// Returns true when the appointment was cancelled.
  Future<bool> cancel(int number) async {
    try {
      await _repo.cancel(number);
    } catch (e, s) {
      // e.g. 409: it can no longer be cancelled.
      developer.log('Cancel failed', error: e, stackTrace: s);
      return false;
    }
    // Drop it from the list already on screen: no reload, no shimmer.
    if (!isClosed) {
      emit(
        AppointmentsState(
          tab: state.tab,
          items: [
            for (final a in state.items)
              if (a.number != number) a,
          ],
          status: AppointmentsStatus.ready,
        ),
      );
    }
    return true;
  }
}
