enum Gender { male, female }

class RegisterParams {
  const RegisterParams({
    required this.firstName,
    required this.middleName,
    required this.familyName,
    required this.gender,
    required this.birthDate,
    required this.civilId,
    required this.email,
    required this.password,
    required this.phone,
    required this.acceptTerms,
  });

  final String firstName, middleName, familyName;

  /// 'female' or 'male'
  final String gender;
  final DateTime birthDate;

  /// 12 digits
  final String civilId;
  final String email, password, phone;
  final bool acceptTerms;
}
