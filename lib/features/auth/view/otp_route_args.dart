import '../../../data/models/verification_challenge.dart';

class OtpRouteArgs {
  const OtpRouteArgs({required this.phone, required this.challenge});

  final String phone;
  final VerificationChallenge challenge;
}
