import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/offer.dart';
import '../../../data/repositories/clinic_repository.dart';

enum OffersStatus { loading, ready, failure }

/// B6 sort options.
enum OffersSort { highest, lowest, soonest }

/// B5 selection. An offer matches if it matches ANY selected value
/// (demo: "تقويم الأسنان" + "تنظيف الأسنان" shows both offers).
class OffersFilter extends Equatable {
  const OffersFilter({
    this.clinics = const {},
    this.specialties = const {},
    this.services = const {},
  });

  /// Clinic names, e.g. "عيادة تجريبية ١".
  final Set<String> clinics;
  final Set<String> specialties;
  final Set<String> services;

  int get count => clinics.length + specialties.length + services.length;
  bool get isEmpty => count == 0;

  /// Chip labels in display order.
  List<String> get values => [...clinics, ...specialties, ...services];

  bool matches(Offer o) =>
      isEmpty ||
      clinics.any(o.clinicLabel.startsWith) ||
      specialties.contains(o.specialty) ||
      services.contains(o.title);

  OffersFilter without(String v) => OffersFilter(
    clinics: {...clinics}..remove(v),
    specialties: {...specialties}..remove(v),
    services: {...services}..remove(v),
  );

  OffersFilter copyWith({
    Set<String>? clinics,
    Set<String>? specialties,
    Set<String>? services,
  }) => OffersFilter(
    clinics: clinics ?? this.clinics,
    specialties: specialties ?? this.specialties,
    services: services ?? this.services,
  );

  @override
  List<Object?> get props => [clinics, specialties, services];
}

class OffersState extends Equatable {
  const OffersState({
    this.source = const [],
    this.filter = const OffersFilter(),
    this.sort = OffersSort.soonest,
    this.clinicOptions = const [],
    this.specialtyOptions = const [],
    this.serviceOptions = const [],
    this.status = OffersStatus.loading,
    this.offline = false,
  });

  final OffersStatus status;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;
  final List<Offer> source;
  final OffersFilter filter;
  final OffersSort sort;
  final List<String> clinicOptions;
  final List<String> specialtyOptions;
  final List<String> serviceOptions;

  List<Offer> get offers {
    final list = source.where(filter.matches).toList();
    switch (sort) {
      case OffersSort.highest:
        list.sort((a, b) => b.percent.compareTo(a.percent));
      case OffersSort.lowest:
        list.sort((a, b) => a.percent.compareTo(b.percent));
      case OffersSort.soonest:
        list.sort((a, b) => a.endDate.compareTo(b.endDate));
    }
    return list;
  }

  OffersState copyWith({
    List<Offer>? source,
    OffersFilter? filter,
    OffersSort? sort,
    List<String>? clinicOptions,
    List<String>? specialtyOptions,
    List<String>? serviceOptions,
    OffersStatus? status,
    bool? offline,
  }) => OffersState(
    source: source ?? this.source,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    clinicOptions: clinicOptions ?? this.clinicOptions,
    specialtyOptions: specialtyOptions ?? this.specialtyOptions,
    serviceOptions: serviceOptions ?? this.serviceOptions,
    status: status ?? this.status,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [
    source,
    filter,
    sort,
    clinicOptions,
    specialtyOptions,
    serviceOptions,
    status,
    offline,
  ];
}

/// B4-Offers / B4-Offers-FromClinic (+ B5 filter, B6 sort).
class OffersCubit extends Cubit<OffersState> {
  OffersCubit(this._repo, {this.clinicId, this.clinicName})
    : super(const OffersState()) {
    load();
  }

  final ClinicRepository _repo;

  /// Set when opened from the clinic page: list starts filtered by it.
  final String? clinicId;
  final String? clinicName;

  /// Every offer, kept so leaving the clinic filter needs no new request.
  List<Offer> _all = const [];

  Future<void> load() async {
    emit(state.copyWith(status: OffersStatus.loading, offline: false));
    try {
      final all = await _repo.allOffers();
      final fromClinic = clinicId == null
          ? null
          : await _repo.clinicOffers(clinicId!);
      final specialties = await _repo.offerSpecialties();
      if (isClosed) return;
      _all = all;
      final names = <String>{
        for (final o in [...all, ...?fromClinic])
          o.clinicLabel.split(' – ').first,
      }.toList()..sort();
      emit(
        state.copyWith(
          status: OffersStatus.ready,
          source: fromClinic ?? all,
          filter: clinicName == null
              ? const OffersFilter()
              : OffersFilter(clinics: {clinicName!}),
          clinicOptions: names,
          specialtyOptions: specialties,
          serviceOptions: {for (final o in all) o.title}.toList(),
        ),
      );
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('Offers load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: OffersStatus.failure,
          offline: isNetworkError(e),
        ),
      );
    }
  }

  int countFor(OffersFilter f) => state.source.where(f.matches).length;

  Future<void> applyFilter(OffersFilter f) async {
    // Leaving the clinic filter shows all offers again (demo: → B4-Offers).
    if (clinicName != null && !f.clinics.contains(clinicName)) {
      emit(state.copyWith(source: _all, filter: f));
    } else {
      emit(state.copyWith(filter: f));
    }
  }

  Future<void> removeValue(String v) => applyFilter(state.filter.without(v));

  void setSort(OffersSort s) => emit(state.copyWith(sort: s));
}
