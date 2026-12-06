import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/clinic.dart';
import '../../../data/models/offer.dart';
import '../../../data/repositories/clinic_repository.dart';

class ClinicState extends Equatable {
  const ClinicState({
    this.clinic,
    this.offers = const [],
    this.offersTotal = 0,
  });

  final Clinic? clinic;

  /// Offers of this branch shown on the page.
  final List<Offer> offers;

  /// All offers of the clinic ("عرض الكل (٤)").
  final int offersTotal;

  @override
  List<Object?> get props => [clinic, offers, offersTotal];
}

/// D1 clinic page (+ D2 hours, D3 address, D4 insurance sheets).
class ClinicCubit extends Cubit<ClinicState> {
  ClinicCubit(this._repo, this.clinicId) : super(const ClinicState()) {
    _load();
  }

  final ClinicRepository _repo;
  final String clinicId;

  Future<void> _load() async {
    final clinic = await _repo.clinic(clinicId);
    final (offers, total) = await _repo.branchOffers(clinicId);
    emit(ClinicState(clinic: clinic, offers: offers, offersTotal: total));
  }
}
