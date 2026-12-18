import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';

import '../../../data/models/clinic.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';

enum HomeStatus { loading, ready, failure }

/// B2 sort options.
enum HomeSort { az, za, nearest, discounts }

/// B3 filter selection.
class HomeFilter extends Equatable {
  const HomeFilter({
    this.emergency = false,
    this.discounts = false,
    this.insurers = const {},
  });

  final bool emergency;
  final bool discounts;

  /// Selected insurance companies; any selection = "يقبل التأمين".
  final Set<String> insurers;

  /// Number shown in "فلتر (n)".
  int get activeCount =>
      (emergency ? 1 : 0) + (discounts ? 1 : 0) + (insurers.isEmpty ? 0 : 1);

  bool matches(Clinic c) =>
      (!emergency || c.emergency) &&
      (!discounts || c.offerLine != null) &&
      (insurers.isEmpty || c.acceptsInsurance);

  HomeFilter copyWith({
    bool? emergency,
    bool? discounts,
    Set<String>? insurers,
  }) => HomeFilter(
    emergency: emergency ?? this.emergency,
    discounts: discounts ?? this.discounts,
    insurers: insurers ?? this.insurers,
  );

  @override
  List<Object?> get props => [emergency, discounts, insurers];
}

class HomeState extends Equatable {
  const HomeState({
    this.feed,
    this.filter = const HomeFilter(),
    this.sort = HomeSort.az,
    this.insuranceCompanies = const [],
    this.status = HomeStatus.loading,
  });

  final HomeFeed? feed;
  final HomeStatus status;

  /// First load still running: the screen shows the skeleton.
  bool get isLoading => status == HomeStatus.loading && feed == null;

  /// Options of "يقبل التأمين" in the filter.
  final List<String> insuranceCompanies;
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
      case HomeSort.nearest:
        break; // Mock order is the distance order.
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
    List<String>? insuranceCompanies,
    HomeStatus? status,
  }) => HomeState(
    feed: feed ?? this.feed,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    insuranceCompanies: insuranceCompanies ?? this.insuranceCompanies,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [feed, filter, sort, insuranceCompanies, status];
}

/// B1 home + B2 sort + B3 filter.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._clinics, this._adverts) : super(const HomeState()) {
    load();
  }

  final ClinicRepository _clinics;
  final HomeRepository _adverts;

  /// One GET /branches feeds banners, offers, "الأكثر بحثاً" and clinics.
  /// Pull-to-refresh keeps the current content and updates it silently.
  Future<void> load() async {
    final base = await _clinics.homeFeed();
    final insurers = await _clinics.insuranceCompanies();

    HomeRemote? remote;
    try {
      remote = await _adverts.fetchHome();
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('Home load failed', error: e, stackTrace: s);
    }
    if (isClosed) return;

    final current =
        state.feed ??
        base.withRemote(
          banners: const [],
          offers: const [],
          mostSearched: const [],
          clinics: const [],
        );

    if (remote == null) {
      emit(
        state.copyWith(
          feed: current,
          insuranceCompanies: insurers,
          status: HomeStatus.failure,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        feed: _withRemote(current, remote),
        insuranceCompanies: insurers,
        status: HomeStatus.ready,
      ),
    );
  }

  /// Language switch: shows the server texts already loaded in [lang].
  /// No request is made; nothing happens before the first load finishes.
  void relocalize(String lang) {
    final feed = state.feed;
    final remote = _adverts.localized(lang);
    if (feed == null || remote == null) return;
    emit(state.copyWith(feed: _withRemote(feed, remote)));
  }

  HomeFeed _withRemote(HomeFeed current, HomeRemote remote) =>
      current.withRemote(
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

  int countFor(HomeFilter f) =>
      state.feed?.clinics.where(f.matches).length ?? 0;

  void applyFilter(HomeFilter f) => emit(state.copyWith(filter: f));
  void setSort(HomeSort s) => emit(state.copyWith(sort: s));
}
