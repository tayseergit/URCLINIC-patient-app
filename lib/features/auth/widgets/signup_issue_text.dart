import '../../../core/l10n/l10n.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_validator.dart';

/// Turns the cubit's validation results into localized field messages.
extension SignupIssueText on SignupIssue {
  String text(AppLocalizations copy) => switch (this) {
    SignupIssue.required => copy.authFieldRequired,
    SignupIssue.civilId => copy.authCivilIdInvalid,
    SignupIssue.email => copy.authEmailInvalid,
    SignupIssue.phone => copy.authPhoneInvalid,
    SignupIssue.passwordTooShort => copy.authPasswordTooShort,
    SignupIssue.terms => copy.authTermsRequired,
  };
}

extension SignupStateErrors on SignupState {
  /// Message for [field], or null when it is valid.
  String? errorFor(SignupField field, AppLocalizations copy) =>
      errors[field]?.text(copy);
}
