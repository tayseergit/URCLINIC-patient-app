import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/profile_cubits.dart';
import '../widgets/edit_profile_form.dart';

/// H2 edit profile. The profile is already loaded (app-level cubit), so the
/// form opens prefilled with no loading.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.select((ProfileCubit c) => c.state.profile);
    // Only if opened before the profile arrived (not reachable from H1).
    if (profile == null) return const Scaffold();
    return EditProfileForm(profile: profile);
  }
}
