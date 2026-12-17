enum SignupField {
  firstName, middleName, familyName, civilId, email,
  phone, birthDate, gender, password, terms,
}

abstract final class SignupValidator {
  static final _civilId = RegExp(r'^\d{12}$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\d+$');

  /// Returns a translation key for each invalid field.
  static Map<SignupField, String> validate({
    required String firstName,
    required String middleName,
    required String familyName,
    required String civilId,
    required String email,
    required String phone,
    required String password,
    required DateTime? birthDate,
    required bool hasGender,
    required bool agreed,
  }) {
    const required = 'errors.required';

    String? check(String value, bool Function(String) isValid, String key) {
      if (value.isEmpty) return required;
      return isValid(value) ? null : key;
    }

    final results = <SignupField, String?>{
      SignupField.firstName: firstName.trim().isEmpty ? required : null,
      SignupField.middleName: middleName.trim().isEmpty ? required : null,
      SignupField.familyName: familyName.trim().isEmpty ? required : null,
      SignupField.civilId:
          check(civilId.trim(), _civilId.hasMatch, 'errors.civilId'),
      SignupField.email: check(email.trim(), _email.hasMatch, 'errors.email'),
      SignupField.phone: check(phone.trim(), _phone.hasMatch, 'errors.phone'),
      SignupField.password:
          check(password, (v) => v.length >= 8, 'errors.password'),
      SignupField.birthDate: birthDate == null ? required : null,
      SignupField.gender: hasGender ? null : required,
      SignupField.terms: agreed ? null : 'errors.terms',
    };

    return {
      for (final entry in results.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
  }
}