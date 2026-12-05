import 'package:equatable/equatable.dart';

enum Gender { male, female }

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

  /// "مريم تجريبي"
  String get displayName => '$firstName $lastName';

  @override
  List<Object?> get props => [email];
}

class Dependant extends Equatable {
  const Dependant({
    required this.id,
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.relation,
    this.birthDate,
    this.gender,
    this.phone,
    this.files = const [],
  });

  final String id;
  final String firstName;
  final String secondName;
  final String lastName;

  /// "أبناء", "أم", ...
  final String relation;
  final DateTime? birthDate;
  final Gender? gender;
  final String? phone;
  final List<String> files;

  /// "مريض تابع تجريبي ١"
  String get displayName => '$firstName $secondName $lastName';

  @override
  List<Object?> get props => [id];
}

class MedicalProfile extends Equatable {
  const MedicalProfile({required this.questions, this.files = const []});

  /// Question -> answer (null = not answered).
  final Map<String, bool?> questions;
  final List<String> files;

  @override
  List<Object?> get props => [questions, files];
}
