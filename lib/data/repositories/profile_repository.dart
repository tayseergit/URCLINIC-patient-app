import '../mock/mock_data.dart';
import '../models/patient.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> profile();

  /// Edits the account holder (PUT /me) and returns the saved profile.
  Future<UserProfile> updateProfile(UserProfile profile);

  /// Saves the account language (PUT /me/preferences).
  Future<void> updateLocale(String code);

  /// Saves the notifications switch (PUT /me/preferences).
  Future<void> updateNotifications(bool on);
  Future<List<Dependant>> dependants();
  Future<Dependant> dependant(String id);

  /// Adds a dependant and returns it with its new id (POST /dependants).
  Future<Dependant> addDependant(DependantInput input);

  /// Edits a dependant (PUT /dependants/{id}).
  Future<Dependant> updateDependant(String id, DependantInput input);
  Future<MedicalProfile> medical();

  /// Mock files a picker returns (X2) for the patient form (H5).
  List<String> pickedPatientFiles();
  Future<int> deletionDaysLeft();

  /// I6 page body: (heading, paragraphs).
  Future<List<(String, List<String>)>> contentPage(String title);
  Future<void> requestDeletion();
  Future<void> restoreAccount();
}

class MockProfileRepository implements ProfileRepository {
  final _dependants = [...MockData.dependants];
  UserProfile _user = MockData.user;

  @override
  Future<UserProfile> profile() async => _user;

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async =>
      _user = profile;

  @override
  Future<void> updateLocale(String code) async {}

  @override
  Future<void> updateNotifications(bool on) async {}

  @override
  Future<List<Dependant>> dependants() async => List.unmodifiable(_dependants);

  @override
  Future<Dependant> addDependant(DependantInput input) async {
    final d = _fromInput('dep${_dependants.length + 1}', input);
    _dependants.add(d);
    return d;
  }

  @override
  Future<Dependant> updateDependant(String id, DependantInput input) async {
    final d = _fromInput(id, input);
    final i = _dependants.indexWhere((e) => e.id == id);
    if (i >= 0) _dependants[i] = d;
    return d;
  }

  static Dependant _fromInput(String id, DependantInput i) => Dependant(
    id: id,
    firstName: i.firstName,
    secondName: i.secondName,
    lastName: i.lastName,
    relationship: i.relationship,
    civilId: i.civilId,
    birthDate: i.birthDate,
    gender: i.gender,
  );

  /// The demo opens the first dependant's data from every row (H6).
  @override
  Future<Dependant> dependant(String id) async => MockData.dependants.first;

  @override
  Future<MedicalProfile> medical() async => MockData.medical;

  @override
  List<String> pickedPatientFiles() => MockData.patientFiles;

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
