import '../mock/mock_data.dart';
import '../models/patient.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> profile();
  Future<List<Dependant>> dependants();
  Future<Dependant> dependant(String id);
  Future<MedicalProfile> medical();
  Future<int> deletionDaysLeft();
  Future<void> requestDeletion();
  Future<void> restoreAccount();
}

class MockProfileRepository implements ProfileRepository {
  @override
  Future<UserProfile> profile() async => MockData.user;

  @override
  Future<List<Dependant>> dependants() async => MockData.dependants;

  /// The demo opens the first dependant's data from every row (H6).
  @override
  Future<Dependant> dependant(String id) async => MockData.dependants.first;

  @override
  Future<MedicalProfile> medical() async => MockData.medical;

  @override
  Future<int> deletionDaysLeft() async => MockData.deletionDaysLeft;

  @override
  Future<void> requestDeletion() async {}

  @override
  Future<void> restoreAccount() async {}
}
