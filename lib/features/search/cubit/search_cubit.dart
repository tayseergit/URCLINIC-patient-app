import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  int countFor(SearchFilter f) => _repo.searchCount(f);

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
