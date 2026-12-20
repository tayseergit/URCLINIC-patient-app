import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/insurance_company.dart';
import '../../../data/models/offer.dart';
import '../../../data/repositories/clinic_repository.dart';

enum ClinicStatus { loading, ready, failure }

class ClinicState extends Equatable {
  const ClinicState({
    this.clinic,
    this.offers = const [],
    this.offersTotal = 0,
    this.insurers = const [],
    this.status = ClinicStatus.loading,
    this.offline = false,
  });

  final Clinic? clinic;

  /// Offers of this branch shown on the page.
  final List<Offer> offers;

  /// All offers of the clinic ("عرض الكل (٤)").
  final int offersTotal;

  /// Insurance companies this branch accepts (D4).
  final List<InsuranceCompany> insurers;
  final ClinicStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  @override
  List<Object?> get props => [
    clinic,
    offers,
    offersTotal,
    insurers,
    status,
    offline,
  ];
}

/// D1 clinic page (+ D2 hours, D3 address, D4 insurance sheets).
class ClinicCubit extends Cubit<ClinicState> {
  ClinicCubit(this._repo, this.clinicId) : super(const ClinicState()) {
    load();
  }

  final ClinicRepository _repo;
  final String clinicId;

  Future<void> load() async {
    emit(const ClinicState());
    try {
      final clinic = await _repo.clinic(clinicId);
      final (offers, total) = await _repo.branchOffers(clinicId);
      final companies = await _insuranceCompanies();
      if (isClosed) return;
      emit(
        ClinicState(
          clinic: clinic,
          offers: offers,
          offersTotal: total,
          insurers: _accepted(clinic, companies),
          status: ClinicStatus.ready,
        ),
      );
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('Clinic load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        ClinicState(status: ClinicStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// The companies of the whole list, or none when they could not be loaded:
  /// only the insurance button is hidden, the clinic page still shows.
  Future<List<InsuranceCompany>> _insuranceCompanies() async {
    try {
      return await _repo.insuranceCompanies(refresh: false);
    } catch (e, s) {
      developer.log('Insurance companies failed', error: e, stackTrace: s);
      return const [];
    }
  }

  /// The companies [clinic] accepts, matched by id.
  static List<InsuranceCompany> _accepted(
    Clinic clinic,
    List<InsuranceCompany> companies,
  ) => [
    for (final c in companies)
      if (clinic.insuranceIds.contains(c.id)) c,
  ];

  /// Language switch: shows the branch already loaded in [lang], no request.
  void relocalize(String lang) {
    final loaded = _repo.localizedBranch(clinicId, lang);
    if (loaded == null || state.status != ClinicStatus.ready) return;
    final (clinic, offers) = loaded;
    emit(
      ClinicState(
        clinic: clinic,
        offers: offers,
        offersTotal: offers.length,
        insurers: _accepted(
          clinic,
          _repo.localizedInsuranceCompanies(lang) ?? state.insurers,
        ),
        status: ClinicStatus.ready,
      ),
    );
  }
}
