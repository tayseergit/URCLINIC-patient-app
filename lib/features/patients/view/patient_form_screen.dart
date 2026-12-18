import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/patient_form_cubit.dart';
import '../widgets/patient_form.dart';
import '../widgets/patient_form_skeleton.dart';

/// H5 "إضافة مريض" (from H4, E3 booking or F1 emergency) and H6
/// "بيانات المريض". "حفظ" saves and returns to the screen that opened it.
class PatientFormScreen extends StatelessWidget {
  const PatientFormScreen({super.key, this.dependantId});

  /// Null = add (H5); set = edit (H6).
  final String? dependantId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => PatientFormCubit(
        c.read<ProfileRepository>(),
        dependantId: dependantId,
      ),
      child: _PatientFormView(editing: dependantId != null),
    );
  }
}

class _PatientFormView extends StatelessWidget {
  const _PatientFormView({required this.editing});

  final bool editing;

  void _onStatus(BuildContext context, PatientFormState state) {
    switch (state.status) {
      case PatientFormStatus.saved:
        context.pop(true);
      case PatientFormStatus.saveFailed:
        final failure = state.failure!;
        showAppToast(
          context,
          failure.fieldErrors.isNotEmpty
              ? context.l10n.commonRequiredFields
              : failure.message(context.l10n),
        );
      case PatientFormStatus.loading:
      case PatientFormStatus.ready:
      case PatientFormStatus.loadFailed:
      case PatientFormStatus.saving:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PatientFormCubit, PatientFormState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: _onStatus,
      builder: (context, s) {
        final showForm = switch (s.status) {
          PatientFormStatus.loading || PatientFormStatus.loadFailed => false,
          _ => true,
        };
        return Scaffold(
          bottomNavigationBar: showForm
              ? AppBottomBar(
                  child: AppButton(
                    context.l10n.profileSave,
                    onPressed: context.read<PatientFormCubit>().save,
                    disabled: s.isSaving,
                  ),
                )
              : null,
          body: SafeArea(
            bottom: false,
            child: switch (s.status) {
              PatientFormStatus.loading => const PatientFormSkeleton(),
              PatientFormStatus.loadFailed => Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Center(
                  child: AppErrorView(
                    offline: s.offline,
                    onRetry: context.read<PatientFormCubit>().load,
                  ),
                ),
              ),
              _ => PatientForm(state: s, editing: editing),
            },
          ),
        );
      },
    );
  }
}
