import 'package:equatable/equatable.dart';

enum Gender { male, female }

/// How a dependant is related to the account holder (API `relationship`).
enum Relationship {
  parent,
  sibling,
  child,
  other;

  static Relationship fromCode(String? code) => values.firstWhere(
    (r) => r.name == code,
    orElse: () => Relationship.other,
  );
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.birthDate,
    required this.gender,
    this.unreadNotifications = 0,
    this.locale = 'ar',
    this.notificationsOn = true,
  });

  final String firstName;
  final String secondName;
  final String lastName;
  final String email;

  /// Local number without +965, e.g. "5555 0123".
  final String phone;
  final DateTime birthDate;
  final Gender gender;
  final int unreadNotifications;

  /// Language saved on the server (API `locale`): 'ar' or 'en'.
  final String locale;

  /// Notifications switch saved on the server (API `notificationsOn`).
  final bool notificationsOn;

  UserProfile copyWith({String? locale, bool? notificationsOn}) => UserProfile(
    firstName: firstName,
    secondName: secondName,
    lastName: lastName,
    email: email,
    phone: phone,
    birthDate: birthDate,
    gender: gender,
    unreadNotifications: unreadNotifications,
    locale: locale ?? this.locale,
    notificationsOn: notificationsOn ?? this.notificationsOn,
  );

  /// "مريم تجريبي"
  String get displayName => '$firstName $lastName';

  @override
  List<Object?> get props => [
    firstName,
    secondName,
    lastName,
    email,
    phone,
    birthDate,
    gender,
    unreadNotifications,
    locale,
    notificationsOn,
  ];
}

class Dependant extends Equatable {
  const Dependant({
    required this.id,
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.relationship,
    this.civilId,
    this.birthDate,
    this.gender,
    this.phone,
    this.files = const [],
  });

  final String id;
  final String firstName;
  final String secondName;
  final String lastName;

  final Relationship relationship;
  final String? civilId;
  final DateTime? birthDate;
  final Gender? gender;
  final String? phone;
  final List<String> files;

  /// "مريض تابع تجريبي ١"
  String get displayName => '$firstName $secondName $lastName';

  @override
  List<Object?> get props => [
    id,
    firstName,
    secondName,
    lastName,
    relationship,
    civilId,
    birthDate,
    gender,
    phone,
    files,
  ];
}

class MedicalProfile extends Equatable {
  const MedicalProfile({required this.questions, this.files = const []});

  /// Question -> answer (null = not answered).
  final Map<String, bool?> questions;
  final List<String> files;

  @override
  List<Object?> get props => [questions, files];
}

/// What the add / edit patient form sends (POST / PUT /dependants).
class DependantInput extends Equatable {
  const DependantInput({
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.civilId,
    required this.birthDate,
    required this.gender,
    required this.relationship,
  });

  final String firstName;
  final String secondName;
  final String lastName;
  final String civilId;
  final DateTime birthDate;
  final Gender gender;
  final Relationship relationship;

  @override
  List<Object?> get props => [
    firstName,
    secondName,
    lastName,
    civilId,
    birthDate,
    gender,
    relationship,
  ];
}
