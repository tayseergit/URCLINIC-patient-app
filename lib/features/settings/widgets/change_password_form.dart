import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_inputs.dart';
import '../cubit/change_password_cubit.dart';

/// Fields and submit button of I2. Owns only the text controllers.
class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key});

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ChangePasswordCubit>().submit(_current.text, _next.text);
  }

  String? _error(ChangePasswordState state, ChangePasswordField field) {
    final copy = context.l10n;
    return switch (state.issues[field]) {
      ChangePasswordIssue.required => copy.authFieldRequired,
      ChangePasswordIssue.tooShort => copy.authPasswordTooShort,
      ChangePasswordIssue.wrongCurrent => copy.settingsWrongCurrentPassword,
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(
            label: copy.settingsCurrentPassword,
            required: true,
            child: AppPasswordField(
              controller: _current,
              hint: copy.settingsCurrentPassword,
              errorText: _error(state, ChangePasswordField.current),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppField(
            label: copy.settingsNewPassword,
            required: true,
            child: AppPasswordField(
              controller: _next,
              hint: copy.settingsNewPassword,
              errorText: _error(state, ChangePasswordField.next),
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
          AppButton(
            copy.settingsChangePassword,
            onPressed: _submit,
            disabled: state.isSubmitting,
          ),
        ],
      ),
    );
  }
}
