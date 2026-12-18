import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/clinic.dart';
import '../../../data/repositories/most_searched_repository.dart';

/// The "الأكثر بحثاً" strip on home. Empty list = the section is hidden.
class MostSearchedCubit extends Cubit<List<Clinic>> {
  MostSearchedCubit(this._repo) : super(const []) {
    load();
  }

  final MostSearchedRepository _repo;

  Future<void> load() async {
    try {
      final items = await _repo.fetch();
      if (!isClosed) emit(items);
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('MostSearched load failed', error: e, stackTrace: s);
    }
  }
}