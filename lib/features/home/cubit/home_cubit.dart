import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/clinic_repository.dart';

enum HomeStatus { loading, ready, failure }

/// B2 sort options.
enum HomeSort { az, za, discounts }

/// B3 filter selection.
class HomeFilter extends Equatable {
  const HomeFilter({
    this.emergency = false,
    this.discounts = false,
    this.insurance = false,
  });

  final bool emergency;
  final bool discounts;

  /// "يقبل التأمين". The server sends no company names yet, so this only
  /// tells whether the branch accepts insurance (see BACKEND_REQUESTS #3).
  final bool insurance;

  /// Number shown in "فلتر (n)".
  int get activeCount =>
      (emergency ? 1 : 0) + (discounts ? 1 : 0) + (insurance ? 1 : 0);

  bool matches(Clinic c) =>
      (!emergency || c.emergency) &&
      (!discounts || c.offerLine != null) &&
      (!insurance || c.acceptsInsurance);

  HomeFilter copyWith({
    bool? emergency,
    bool? discounts,
    bool? insurance,
  }) => HomeFilter(
    emergency: emergency ?? this.emergency,
    discounts: discounts ?? this.discounts,
    insurance: insurance ?? this.insurance,
  );

  @override
  List<Object?> get props => [emergency, discounts, insurance];
}

class HomeState extends Equatable {
  const HomeState({
    this.feed,
    this.filter = const HomeFilter(),
    this.sort = HomeSort.az,
    this.status = HomeStatus.loading,
    this.offline = false,
  });

  final HomeFeed? feed;
  final HomeStatus status;

  /// The load failed because there is no internet connection (vs. an
  /// unknown error). Only meaningful when [status] is [HomeStatus.failure].
  final bool offline;

  final HomeFilter filter;
  final HomeSort sort;

  /// "العيادات" list after filter and sort.
  List<Clinic> get clinics {
    final list = [...?feed?.clinics.where(filter.matches)];
    switch (sort) {
      case HomeSort.az:
        list.sort((a, b) => a.label.compareTo(b.label));
      case HomeSort.za:
        list.sort((a, b) => b.label.compareTo(a.label));
      case HomeSort.discounts:
        list.sort(
          (a, b) =>
              (a.offerLine == null ? 1 : 0) - (b.offerLine == null ? 1 : 0),
        );
    }
    return list;
  }

  HomeState copyWith({
    HomeFeed? feed,
    HomeFilter? filter,
    HomeSort? sort,
    HomeStatus? status,
    bool? offline,
  }) => HomeState(
    feed: feed ?? this.feed,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    status: status ?? this.status,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [
    feed,
    filter,
    sort,
    status,
    offline,
  ];
}

/// B1 home + B2 sort + B3 filter.
///
/// The home is all or nothing: it stays in [HomeStatus.loading] until every
/// request it needs has finished, then it is either ready or a failure.
class HomeCubit extends Cubit<HomeState> {
  /// [autoLoad] false at app level: the splash starts the load after sign-in.
  HomeCubit(
    this._clinics,
    this._adverts,
    this._appointments, {
    bool autoLoad = true,
  }) : super(const HomeState()) {
    if (autoLoad) load();
  }

  final ClinicRepository _clinics;
  final HomeRepository _adverts;
  final AppointmentRepository _appointments;

  /// Loads everything the screen shows. The first load (and a retry after a
  /// failure) shows the skeleton; a refresh keeps the current content and a
  /// failed refresh leaves it untouched.
  Future<void> load() async {
    final hasContent = state.feed != null;
    if (!hasContent) {
      emit(state.copyWith(status: HomeStatus.loading, offline: false));
    }

    try {
      final base = await _clinics.homeFeed();
      // Both run together. GET /branches is required: its error is the
      // one reported. The next appointment never throws (see below).
      final nextFuture = _nextAppointment();
      final remote = await _adverts.fetchHome();
      final next = await nextFuture;
      if (isClosed) return;

      emit(
        state.copyWith(
          feed: _withRemote(state.feed ?? base, remote, next),
          status: HomeStatus.ready,
        ),
      );
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('Home load failed', error: e, stackTrace: s);
      if (isClosed || hasContent) return;
      emit(
        state.copyWith(status: HomeStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// The next upcoming appointment, or null when there is none or it could
  /// not be loaded: only its card is hidden, the home still shows.
  Future<Appointment?> _nextAppointment() async {
    try {
      final items = await _appointments.list(AppointmentsTab.upcoming);
      return items.firstOrNull;
    } catch (e, s) {
      developer.log('Next appointment failed', error: e, stackTrace: s);
      return null;
    }
  }

  /// Language switch: shows the server texts already loaded in [lang].
  /// No request is made; nothing happens before the first load finishes.
  void relocalize(String lang) {
    final feed = state.feed;
    final remote = _adverts.localized(lang);
    if (feed == null || remote == null) return;
    final next =
        _appointments.localized(AppointmentsTab.upcoming, lang)?.firstOrNull ??
        feed.nextAppointment;
    emit(state.copyWith(feed: _withRemote(feed, remote, next)));
  }

  HomeFeed _withRemote(
    HomeFeed current,
    HomeRemote remote,
    Appointment? next,
  ) => current.withRemote(
    nextAppointment: next,
    banners: [
      for (final a in remote.adverts)
        if (a.type == 'banner')
          HomeBanner(
            clinicId: '${a.branchId}',
            clinicLabel: '',
            imageUrl: a.imageUrl,
          ),
    ],
    offers: remote.offers,
    mostSearched: remote.mostSearched,
    clinics: remote.clinics,
  );

  /// Sign-out: the next account must not see this one's home.
  void reset() => emit(const HomeState());

  int countFor(HomeFilter f) =>
      state.feed?.clinics.where(f.matches).length ?? 0;

  void applyFilter(HomeFilter f) => emit(state.copyWith(filter: f));
  void setSort(HomeSort s) => emit(state.copyWith(sort: s));
}
