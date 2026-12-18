import 'package:equatable/equatable.dart';

class Account extends Equatable {
  const Account({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.familyName,
    required this.email,
    required this.phone,
    required this.emailVerified,
  });

  final int id;
  final String firstName, middleName, familyName, email, phone;
  final bool emailVerified;

  @override
  List<Object?> get props => [
    id,
    firstName,
    middleName,
    familyName,
    email,
    phone,
    emailVerified,
  ];
}
