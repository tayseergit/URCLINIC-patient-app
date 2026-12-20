import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/models/insurance_company.dart';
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
    this.insurerIds = const {},
  });

  final bool emergency;
  final bool discounts;

  /// Selected insurance companies (ids); any selection = "يقبل التأمين".
  /// A branch matches when it accepts at least one of them.
  final Set<int> insurerIds;

  /// Number shown in "فلتر (n)".
  int get activeCount =>
      (emergency ? 1 : 0) + (discounts ? 1 : 0) + (insurerIds.isEmpty ? 0 : 1);

  bool matches(Clinic c) =>
      (!emergency || c.emergency) &&
      (!discounts || c.offerLine != null) &&
      (insurerIds.isEmpty || c.insuranceIds.any(insurerIds.contains));

  HomeFilter copyWith({
    bool? emergency,
    bool? discounts,
    Set<int>? insurerIds,
  }) => HomeFilter(
    emergency: emergency ?? this.emergency,
    discounts: discounts ?? this.discounts,
    insurerIds: insurerIds ?? this.insurerIds,
  );

  @override
  List<Object?> get props => [emergency, discounts, insurerIds];
}

class HomeState extends Equatable {
  const HomeState({
    this.feed,
    this.filter = const HomeFilter(),
    this.sort = HomeSort.az,
    this.insuranceCompanies = const [],
    this.status = HomeStatus.loading,
    this.offline = false,
  });

  final HomeFeed? feed;
  final HomeStatus status;

  /// Options of "يقبل التأمين" in the filter.
  final List<InsuranceCompany> insuranceCompanies;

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
    List<InsuranceCompany>? insuranceCompanies,
    HomeStatus? status,
    bool? offline,
  }) => HomeState(
    feed: feed ?? this.feed,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    insuranceCompanies: insuranceCompanies ?? this.insuranceCompanies,
    status: status ?? this.status,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [
    feed,
    filter,
    sort,
    insuranceCompanies,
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
      final insurersFuture = _insuranceCompanies();
      final remote = await _adverts.fetchHome();
      final next = await nextFuture;
      final insurers = await insurersFuture;
      if (isClosed) return;

      emit(
        state.copyWith(
          feed: _withRemote(state.feed ?? base, remote, next),
          insuranceCompanies: insurers,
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

  /// The insurance companies of the filter, or none when they could not be
  /// loaded: only the insurance option is hidden, the home still shows.
  Future<List<InsuranceCompany>> _insuranceCompanies() async {
    try {
      return await _clinics.insuranceCompanies();
    } catch (e, s) {
      developer.log('Insurance companies failed', error: e, stackTrace: s);
      return const [];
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
    emit(
      state.copyWith(
        feed: _withRemote(feed, remote, next),
        insuranceCompanies: _clinics.localizedInsuranceCompanies(lang),
      ),
    );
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
