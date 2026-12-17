import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/models/patient.dart';
import '../cubit/signup_cubit.dart';
import '../domain/repositories/auth_repository.dart';
import '../widgets/auth_widgets.dart';
import 'otp_route_args.dart';
import 'login_screen.dart';

/// A3-Empty (no [provider]) and A4-Prefilled (after Apple / Google).
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key, this.provider, this.prefill});

  /// "Apple" or "Google"; null = normal sign up (A3).
  final String? provider;

  /// Data shared by the provider (A4).
  final UserProfile? prefill;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A4 arrives with the terms already accepted.
      create: (c) =>
          SignupCubit(c.read<AuthRepository>(), agreed: provider != null),
      child: _SignupView(provider: provider, prefill: prefill),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView({this.provider, this.prefill});

  final String? provider;
  final UserProfile? prefill;

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  late final _first = TextEditingController(text: widget.prefill?.firstName);
  final _second = TextEditingController();
  late final _last = TextEditingController(text: widget.prefill?.lastName);
  final _civilId = TextEditingController();
  late final _email = TextEditingController(text: widget.prefill?.email);
  final _phone = TextEditingController();
  final _password = TextEditingController();

  bool get _isSocial => widget.provider != null;

  @override
  void dispose() {
    for (final c in [
      _first,
      _second,
      _last,
      _civilId,
      _email,
      _phone,
      _password,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = context.read<SignupCubit>();
    await cubit.submit(
      firstName: _first.text,
      middleName: _second.text,
      familyName: _last.text,
      civilId: _civilId.text,
      email: _email.text,
      password: _password.text,
      phone: _phone.text,
    );

    final state = cubit.state;
    if (!mounted ||
        state.status != SignupStatus.success ||
        state.challenge == null) {
      return;
    }

    context.push(
      AppRoutes.otp,
      extra: OtpRouteArgs(phone: _phone.text, challenge: state.challenge!),
    );
  }

  void _openContent() => context.push(AppRoutes.content);

  @override
  Widget build(BuildContext context) {
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s24,
      children: [
        if (_isSocial) ...[
          AppHeader(title: AuthStrings.completeTitle),
          Transform.translate(
            offset: const Offset(0, -AppSpacing.s12),
            child: Text(
              AuthStrings.completeSubtitle(widget.provider!),
              style: AppText.caption.copyWith(fontSize: 13, height: 1.55),
            ),
          ),
        ],
        _group([
          _text(AppStrings.firstName, _first),
          _text(AppStrings.secondName, _second),
          _text(AppStrings.lastName, _last),
        ]),
        _group([
          AppField(
            label: AuthStrings.civilId,
            required: true,
            child: AppTextField(
              controller: _civilId,
              hint: AuthStrings.civilId,
              keyboardType: TextInputType.number,
              ltr: true,
            ),
          ),
          AppField(
            label: AppStrings.email,
            required: true,
            child: AppTextField(
              controller: _email,
              hint: AppStrings.email,
              keyboardType: TextInputType.emailAddress,
              ltr: true,
            ),
          ),
          AppField(
            label: AppStrings.phone,
            required: true,
            child: AppPhoneField(controller: _phone),
          ),
        ]),
        BlocBuilder<SignupCubit, SignupState>(
          builder: (context, state) {
            final cubit = context.read<SignupCubit>();
            return _group([
              AppField(
                label: AppStrings.birthDate,
                required: true,
                child: AppDateField(
                  value: state.birthDate,
                  onChanged: cubit.setBirthDate,
                ),
              ),
              AppField(
                label: AppStrings.gender,
                required: true,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppSegmented<Gender>(
                    full: false,
                    selected: state.gender,
                    onChanged: cubit.setGender,
                    options: const [
                      (Gender.male, AppStrings.male),
                      (Gender.female, AppStrings.female),
                    ],
                  ),
                ),
              ),
            ]);
          },
        ),
        // A4 has no password: the account uses Apple / Google.
        if (!_isSocial)
          AppField(
            label: AppStrings.password,
            required: true,
            child: AppPasswordField(
              controller: _password,
              hint: AppStrings.password,
            ),
          ),
        BlocBuilder<SignupCubit, SignupState>(
          buildWhen: (a, b) => a.agreed != b.agreed,
          builder: (context, state) => AgreeTermsCheckbox(
            value: state.agreed,
            onChanged: context.read<SignupCubit>().setAgreed,
            onOpenTerms: _openContent,
            onOpenPrivacy: _openContent,
          ),
        ),
        AppButton(AuthStrings.createAccount, onPressed: _submit),
        if (!_isSocial)
          AuthSwitchLine(
            prompt: AuthStrings.haveAccount,
            action: AuthStrings.login,
            onTap: () => context.go(AppRoutes.login),
          ),
      ],
    );

    return Scaffold(
      body: _isSocial
          ? SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
                  32,
                ),
                child: form,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  const AuthHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s24,
                      AppSpacing.s16,
                      32,
                    ),
                    child: form,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _group(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s12,
    children: children,
  );

  Widget _text(String label, TextEditingController c) => AppField(
    label: label,
    required: true,
    child: AppTextField(controller: c, hint: label),
  );
}
