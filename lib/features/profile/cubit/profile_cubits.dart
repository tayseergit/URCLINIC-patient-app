import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

enum ProfileStatus { loading, ready, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.offline = false,
    this.saving = false,
  });

  final ProfileStatus status;
  final UserProfile? profile;

  /// The load failed for lack of internet (only when [status] is failure).
  final bool offline;

  /// "تحديث" request in flight (H2).
  final bool saving;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    bool? offline,
    bool? saving,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    offline: offline ?? this.offline,
    saving: saving ?? this.saving,
  );

  @override
  List<Object?> get props => [status, profile, offline, saving];
}

/// H1 / H2: the account holder. Lives at app level: the splash loads it once
/// after sign-in, and the profile and edit screens read it without loading.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo) : super(const ProfileState());

  final ProfileRepository _repo;

  /// The first load (and a retry after a failure) shows the loading state; a
  /// refresh keeps the current profile.
  Future<void> load() async {
    final hasContent = state.profile != null;
    if (!hasContent) emit(const ProfileState());
    try {
      final p = await _repo.profile();
      if (isClosed) return;
      emit(ProfileState(status: ProfileStatus.ready, profile: p));
    } catch (e, s) {
      developer.log('Profile load failed', error: e, stackTrace: s);
      if (isClosed || hasContent) return;
      emit(
        ProfileState(status: ProfileStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// H2 "تحديث". Returns true when saved; the screen pops on true.
  Future<bool> update(UserProfile edited) async {
    if (state.saving) return false;
    emit(state.copyWith(saving: true));
    try {
      final saved = await _repo.updateProfile(edited);
      if (isClosed) return false;
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          // The API profile has no unread count: keep the one already shown.
          profile: UserProfile(
            firstName: saved.firstName,
            secondName: saved.secondName,
            lastName: saved.lastName,
            email: saved.email,
            phone: saved.phone,
            birthDate: saved.birthDate,
            gender: saved.gender,
            unreadNotifications: edited.unreadNotifications,
            locale: state.profile?.locale ?? saved.locale,
            notificationsOn:
                state.profile?.notificationsOn ?? saved.notificationsOn,
          ),
        ),
      );
      return true;
    } catch (e, s) {
      developer.log('Profile update failed', error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(saving: false));
      return false;
    }
  }

  /// Settings language: saves it on the server, then updates the profile so
  /// the app applies it. Returns false (nothing changed) when the save fails.
  Future<bool> setLocale(String code) async {
    try {
      await _repo.updateLocale(code);
      if (isClosed) return false;
      final p = state.profile;
      if (p != null) emit(state.copyWith(profile: p.copyWith(locale: code)));
      return true;
    } catch (e, s) {
      developer.log('Locale update failed', error: e, stackTrace: s);
      return false;
    }
  }

  /// Settings notifications switch: saves it on the server, then updates the
  /// profile. Returns false (nothing changed) when the save fails.
  Future<bool> setNotifications(bool on) async {
    try {
      await _repo.updateNotifications(on);
      if (isClosed) return false;
      final p = state.profile;
      if (p != null) {
        emit(state.copyWith(profile: p.copyWith(notificationsOn: on)));
      }
      return true;
    } catch (e, s) {
      developer.log('Notifications update failed', error: e, stackTrace: s);
      return false;
    }
  }

  /// Sign-out: the next account must not see this one's data.
  void reset() => emit(const ProfileState());
}

class MedicalState extends Equatable {
  const MedicalState({this.answers = const {}});

  /// Question → yes / no / unanswered.
  final Map<String, bool?> answers;

  @override
  List<Object?> get props => [answers];
}

/// H3 medical file: yes/no answers. The reports have their own cubit.
class MedicalCubit extends Cubit<MedicalState> {
  MedicalCubit(this._repo, {bool filled = false})
    : super(const MedicalState()) {
    _repo.medical().then((m) {
      if (isClosed) return;
      emit(MedicalState(answers: m.questions));
      if (filled) {
        final q = m.questions.keys.toList();
        // Demo H3-Medical-Filled: الضغط "لا", السكر "نعم".
        if (q.length >= 2) {
          answer(q[0], false);
          answer(q[1], true);
        }
      }
    });
  }

  final ProfileRepository _repo;

  void answer(String question, bool value) =>
      emit(MedicalState(answers: {...state.answers, question: value}));
}
