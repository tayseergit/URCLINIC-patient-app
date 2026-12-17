import '../entities/account.dart';
import '../entities/register_params.dart';
import '../entities/verification_challenge.dart';

/// All methods throw Failure on error.
abstract class AuthRepository {
  Future<Account> login(String email, String password);
  Future<Account> restoreAccount(String email, String password);
  Future<VerificationChallenge> register(RegisterParams params);
  Future<Account> verifyRegistration(String challenge, String code);
  Future<VerificationChallenge> resendCode(String challenge);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String email, String token, String password);
  Future<Account?> currentAccount();
  Future<void> logout();
}