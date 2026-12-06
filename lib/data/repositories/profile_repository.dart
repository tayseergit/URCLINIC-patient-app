import '../mock/mock_data.dart';
import '../models/patient.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> profile();
  Future<List<Dependant>> dependants();
  Future<Dependant> dependant(String id);
  Future<MedicalProfile> medical();

  /// Mock files a picker returns (X2): medical file (H3) / patient (H5).
  List<String> pickedMedicalFiles();
  List<String> pickedPatientFiles();
  List<String> relations();
  Future<int> deletionDaysLeft();

  /// I6 page body: (heading, paragraphs).
  Future<List<(String, List<String>)>> contentPage(String title);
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
  List<String> pickedMedicalFiles() => MockData.medicalFiles;

  @override
  List<String> pickedPatientFiles() => MockData.patientFiles;

  @override
  List<String> relations() => MockData.relations;

  @override
  Future<int> deletionDaysLeft() async => MockData.deletionDaysLeft;

  /// Every page shows the demo's placeholder text.
  @override
  Future<List<(String, List<String>)>> contentPage(String title) async =>
      MockData.contentSections;

  @override
  Future<void> requestDeletion() async {}

  @override
  Future<void> restoreAccount() async {}
}
