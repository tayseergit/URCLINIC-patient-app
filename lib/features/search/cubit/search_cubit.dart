import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/strings/app_strings.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.filter = const SearchFilter(),
    this.results = const [],
    this.options,
  });

  final String query;
  final SearchFilter filter;
  final List<SearchResult> results;
  final SearchFilterOptions? options;

  /// C1-BeforeTyping: nothing typed and no filter.
  bool get isIdle => query.trim().isEmpty && filter.isEmpty;

  SearchState copyWith({
    String? query,
    SearchFilter? filter,
    List<SearchResult>? results,
    SearchFilterOptions? options,
  }) => SearchState(
    query: query ?? this.query,
    filter: filter ?? this.filter,
    results: results ?? this.results,
    options: options ?? this.options,
  );

  @override
  List<Object?> get props => [query, filter, results, options];
}

/// C1 search + C2 filter.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repo, {String query = '', SearchFilter? filter})
    : super(SearchState(query: query, filter: filter ?? const SearchFilter())) {
    _init();
  }

  final ClinicRepository _repo;

  Future<void> _init() async {
    emit(state.copyWith(options: await _repo.searchFilterOptions()));
    await _refresh();
  }

  Future<void> _refresh() async {
    final results = await _repo.search(state.query, state.filter);
    if (!isClosed) emit(state.copyWith(results: results));
  }

  Future<void> setQuery(String q) async {
    emit(state.copyWith(query: q));
    await _refresh();
  }

  Future<void> applyFilter(SearchFilter f) async {
    emit(state.copyWith(filter: f));
    await _refresh();
  }

  /// Removes one chip (C1-Chips "إزالة …").
  Future<void> removeChip(String label) {
    final f = state.filter;
    return applyFilter(
      SearchFilter(
        specialties: {...f.specialties}..remove(label),
        clinics: {...f.clinics}..remove(label),
        services: {...f.services}..remove(label),
        insurers: {...f.insurers}..remove(label),
        gender: chipLabel(f.gender) == label ? null : f.gender,
        emergency: f.emergency && label != emergencyLabel,
        discounts: f.discounts && label != discountsLabel,
      ),
    );
  }

  int countFor(SearchFilter f) => _repo.searchCount(f);

  static const emergencyLabel = SearchStrings.emergency;
  static const discountsLabel = SearchStrings.discounts;
  static String? chipLabel(DoctorGender? g) => switch (g) {
    DoctorGender.male => SearchStrings.male,
    DoctorGender.female => SearchStrings.female,
    null => null,
  };

  /// Chips shown above the results, in the demo order.
  List<String> get chips {
    final f = state.filter;
    return [
      ...f.specialties,
      ...f.clinics,
      ...f.services,
      ...f.insurers,
      ?chipLabel(f.gender),
      if (f.emergency) emergencyLabel,
      if (f.discounts) discountsLabel,
    ];
  }
}
