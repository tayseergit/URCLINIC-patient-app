import 'package:equatable/equatable.dart';

import 'appointment.dart';
import 'clinic.dart';
import 'offer.dart';

class HomeBanner extends Equatable {
  const HomeBanner({
    required this.clinicId,
    required this.clinicLabel,
    this.text,
  });

  final String clinicId;
  final String clinicLabel;

  /// Null = image placeholder banner.
  final String? text;

  @override
  List<Object?> get props => [clinicId, text];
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

  @override
  List<Object?> get props =>
      [greeting, firstName, nextAppointment, banners, offers, clinics];
}

enum SearchResultType { doctor, clinic, specialty, service }

class SearchResult extends Equatable {
  const SearchResult({
    required this.type,
    required this.title,
    this.subtitle,
    this.targetId,
  });

  final SearchResultType type;
  final String title;

  /// e.g. "التخصص: طب الأسنان العام"
  final String? subtitle;
  final String? targetId;

  @override
  List<Object?> get props => [type, title];
}
