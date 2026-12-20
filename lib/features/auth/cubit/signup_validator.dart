enum SignupField {
  firstName,
  middleName,
  familyName,
  civilId,
  email,
  phone,
  birthDate,
  gender,
  password,
  terms,
}

/// Why a field failed validation. The view turns it into localized text.
enum SignupIssue {
  required,
  civilId,
  email,
  phone,
  passwordTooShort,
  terms,

  /// Reported by the server: already registered.
  taken,
}

abstract final class SignupValidator {
  static final _civilId = RegExp(r'^\d{12}$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\d+$');

  /// Returns the issue for each invalid field.
  static Map<SignupField, SignupIssue> validate({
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
    const required = SignupIssue.required;

    SignupIssue? check(
      String value,
      bool Function(String) isValid,
      SignupIssue issue,
    ) {
      if (value.isEmpty) return required;
      return isValid(value) ? null : issue;
    }

    final results = <SignupField, SignupIssue?>{
      SignupField.firstName: firstName.trim().isEmpty ? required : null,
      SignupField.middleName: middleName.trim().isEmpty ? required : null,
      SignupField.familyName: familyName.trim().isEmpty ? required : null,
      SignupField.civilId: check(
        civilId.trim(),
        _civilId.hasMatch,
        SignupIssue.civilId,
      ),
      SignupField.email: check(
        email.trim(),
        _email.hasMatch,
        SignupIssue.email,
      ),
      SignupField.phone: check(
        phone.trim(),
        _phone.hasMatch,
        SignupIssue.phone,
      ),
      SignupField.password: check(
        password,
        (v) => v.length >= 8,
        SignupIssue.passwordTooShort,
      ),
      SignupField.birthDate: birthDate == null ? required : null,
      SignupField.gender: hasGender ? null : required,
      SignupField.terms: agreed ? null : SignupIssue.terms,
    };

    return {
      for (final entry in results.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
  }
}
