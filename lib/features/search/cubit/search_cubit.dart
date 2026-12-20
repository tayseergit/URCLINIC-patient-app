import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';

enum SearchStatus { loading, ready, failure }

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.filter = const SearchFilter(),
    this.results = const [],
    this.options,
    this.status = SearchStatus.loading,
    this.offline = false,
  });

  final String query;
  final SearchFilter filter;
  final List<SearchResult> results;
  final SearchFilterOptions? options;
  final SearchStatus status;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  /// C1-BeforeTyping: nothing typed and no filter.
  bool get isIdle => query.trim().isEmpty && filter.isEmpty;

  SearchState copyWith({
    String? query,
    SearchFilter? filter,
    List<SearchResult>? results,
    SearchFilterOptions? options,
    SearchStatus? status,
    bool? offline,
  }) => SearchState(
    query: query ?? this.query,
    filter: filter ?? this.filter,
    results: results ?? this.results,
    options: options ?? this.options,
    status: status ?? this.status,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [query, filter, results, options, status, offline];
}

/// C1 search + C2 filter.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repo, {String query = '', SearchFilter? filter})
    : super(SearchState(query: query, filter: filter ?? const SearchFilter())) {
    load();
  }

  final ClinicRepository _repo;

  /// Loads the branches the search runs on (once), then the first results.
  /// Also the retry after a failure.
  Future<void> load() async {
    emit(state.copyWith(status: SearchStatus.loading, offline: false));
    try {
      final options = await _repo.searchFilterOptions();
      final results = await _repo.search(state.query, state.filter);
      if (isClosed) return;
      emit(
        state.copyWith(
          options: options,
          results: results,
          status: SearchStatus.ready,
        ),
      );
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('Search load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SearchStatus.failure,
          offline: isNetworkError(e),
        ),
      );
    }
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
  Future<void> removeChip(SearchChip chip) {
    final f = state.filter;
    final v = chip.value;
    return applyFilter(
      SearchFilter(
        specialties: chip.kind == SearchChipKind.specialty
            ? ({...f.specialties}..remove(v))
            : f.specialties,
        clinics: chip.kind == SearchChipKind.clinic
            ? ({...f.clinics}..remove(v))
            : f.clinics,
        services: chip.kind == SearchChipKind.service
            ? ({...f.services}..remove(v))
            : f.services,
        insurers: chip.kind == SearchChipKind.insurer
            ? ({...f.insurers}..remove(v))
            : f.insurers,
        gender: chip.kind == SearchChipKind.gender ? null : f.gender,
        emergency: f.emergency && chip.kind != SearchChipKind.emergency,
        discounts: f.discounts && chip.kind != SearchChipKind.discounts,
      ),
    );
  }

  int countFor(SearchFilter f) => _repo.searchCount(state.query, f);

  /// Chips shown above the results, in the demo order. Labels are resolved
  /// in the view so they follow the app language.
  List<SearchChip> get chips {
    final f = state.filter;
    return [
      for (final v in f.specialties) SearchChip(SearchChipKind.specialty, v),
      for (final v in f.clinics) SearchChip(SearchChipKind.clinic, v),
      for (final v in f.services) SearchChip(SearchChipKind.service, v),
      for (final v in f.insurers) SearchChip(SearchChipKind.insurer, v),
      if (f.gender != null) SearchChip(SearchChipKind.gender, f.gender!.name),
      if (f.emergency) const SearchChip(SearchChipKind.emergency),
      if (f.discounts) const SearchChip(SearchChipKind.discounts),
    ];
  }
}

enum SearchChipKind {
  specialty,
  clinic,
  service,
  insurer,
  gender,
  emergency,
  discounts,
}

/// One removable chip. [value] is the data value (name, or gender name).
class SearchChip extends Equatable {
  const SearchChip(this.kind, [this.value]);

  final SearchChipKind kind;
  final String? value;

  @override
  List<Object?> get props => [kind, value];
}
