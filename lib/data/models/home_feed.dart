import 'package:equatable/equatable.dart';

import 'appointment.dart';
import 'clinic.dart';
import 'doctor.dart';
import 'offer.dart';

export 'doctor.dart' show DoctorGender;

class HomeBanner extends Equatable {
  const HomeBanner({
    required this.clinicId,
    required this.clinicLabel,
    this.text,
    this.imageUrl,
  });

  final String clinicId;
  final String clinicLabel;

  /// Null = image placeholder banner.
  final String? text;
  final String? imageUrl;

  @override
  List<Object?> get props => [clinicId, text, imageUrl];
}

class HomeFeed extends Equatable {
  const HomeFeed({
    required this.greeting,
    required this.firstName,
    required this.hasUnreadNotifications,
    this.nextAppointment,
    this.banners = const [],
    this.offers = const [],
    this.mostSearched = const [],
    this.clinics = const [],
  });

  /// "مساء الخير"
  final String greeting;
  final String firstName;
  final bool hasUnreadNotifications;
  final Appointment? nextAppointment;
  final List<HomeBanner> banners;
  final List<Offer> offers;
  final List<Clinic> mostSearched;
  final List<Clinic> clinics;

  /// [nextAppointment] is null when the user has none or it failed to load.
  HomeFeed withRemote({
    required Appointment? nextAppointment,
    required List<HomeBanner> banners,
    required List<Offer> offers,
    required List<Clinic> mostSearched,
    required List<Clinic> clinics,
  }) => HomeFeed(
    greeting: greeting,
    firstName: firstName,
    hasUnreadNotifications: hasUnreadNotifications,
    nextAppointment: nextAppointment,
    banners: banners,
    offers: offers,
    mostSearched: mostSearched,
    clinics: clinics,
  );

  @override
  List<Object?> get props => [
    greeting,
    firstName,
    hasUnreadNotifications,
    nextAppointment,
    banners,
    offers,
    mostSearched,
    clinics,
  ];
}

enum SearchResultType { doctor, clinic, specialty, service }

class SearchResult extends Equatable {
  const SearchResult({
    required this.type,
    required this.title,
    this.subtitle,
    this.targetId,
    this.clinicId,
    this.clinicLabel,
    this.departmentId,
    this.departmentName,
  });

  final SearchResultType type;
  final String title;

  /// A ready-made second line (the mock). The API results leave it null and
  /// the view builds it from [clinicLabel] and [departmentName].
  final String? subtitle;

  /// Doctor id for a doctor, clinic id for a clinic.
  final String? targetId;

  /// The clinic (branch) the result belongs to, its label, and (specialty
  /// and service results) the department it points to.
  final String? clinicId;
  final String? clinicLabel;
  final String? departmentId;
  final String? departmentName;

  @override
  List<Object?> get props => [
    type,
    title,
    subtitle,
    targetId,
    clinicId,
    departmentId,
  ];
}

/// C2 search filter.
class SearchFilter extends Equatable {
  const SearchFilter({
    this.specialties = const {},
    this.clinics = const {},
    this.services = const {},
    this.insurers = const {},
    this.gender,
    this.emergency = false,
    this.discounts = false,
  });

  final Set<String> specialties;
  final Set<String> clinics;
  final Set<String> services;
  final Set<String> insurers;
  final DoctorGender? gender;
  final bool emergency;
  final bool discounts;

  /// Number of choices, for "فلتر (n)".
  int get count =>
      specialties.length +
      clinics.length +
      services.length +
      insurers.length +
      (gender == null ? 0 : 1) +
      (emergency ? 1 : 0) +
      (discounts ? 1 : 0);

  bool get isEmpty => count == 0;

  SearchFilter copyWith({
    Set<String>? specialties,
    Set<String>? clinics,
    Set<String>? services,
    Set<String>? insurers,
    DoctorGender? Function()? gender,
    bool? emergency,
    bool? discounts,
  }) => SearchFilter(
    specialties: specialties ?? this.specialties,
    clinics: clinics ?? this.clinics,
    services: services ?? this.services,
    insurers: insurers ?? this.insurers,
    gender: gender != null ? gender() : this.gender,
    emergency: emergency ?? this.emergency,
    discounts: discounts ?? this.discounts,
  );

  @override
  List<Object?> get props => [
    specialties,
    clinics,
    services,
    insurers,
    gender,
    emergency,
    discounts,
  ];
}

/// Option lists of the C2 filter accordions.
class SearchFilterOptions {
  const SearchFilterOptions({
    required this.specialties,
    required this.clinics,
    required this.services,
    required this.insurers,
  });

  final List<String> specialties;
  final List<String> clinics;
  final List<String> services;
  final List<String> insurers;
}
