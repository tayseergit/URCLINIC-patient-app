import '../../domain/entities/account.dart';

class AccountModel extends Account {
  const AccountModel({
    required super.id,
    required super.firstName,
    required super.middleName,
    required super.familyName,
    required super.email,
    required super.phone,
    required super.emailVerified,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>;
    return AccountModel(
      id: json['id'] as int,
      firstName: name['first'] as String,
      middleName: name['middle'] as String,
      familyName: name['family'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      emailVerified: json['emailVerified'] as bool,
    );
  }
}