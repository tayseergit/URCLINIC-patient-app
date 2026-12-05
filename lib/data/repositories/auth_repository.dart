/// Auth flows. The demo has no validation: every call succeeds.
abstract interface class AuthRepository {
  Future<void> login({required String email, required String password});
  Future<void> signup();
  Future<void> socialLogin();
  Future<void> verifyOtp(String code);
  Future<void> sendPasswordReset(String email);
  Future<void> logout();
}

class MockAuthRepository implements AuthRepository {
  @override
  Future<void> login({required String email, required String password}) async {}
  @override
  Future<void> signup() async {}
  @override
  Future<void> socialLogin() async {}
  @override
  Future<void> verifyOtp(String code) async {}
  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> logout() async {}
}
