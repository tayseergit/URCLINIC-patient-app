class VerificationChallenge {
  const VerificationChallenge({
    required this.challenge,
    required this.expiresIn,
    required this.channel,
  });

  final String challenge;
  final int expiresIn;

  /// 'sms' or 'email'
  final String channel;
}
