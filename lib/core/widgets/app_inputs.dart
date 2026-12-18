import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import '../utils/ar_date.dart';
import 'app_field.dart';
import 'app_icon.dart';
import '../l10n/l10n.dart';

/// Password input with show/hide eye (`.up-pw` + `.up-eye`).
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.controller,
    this.hint,
    this.errorText,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      onSubmitted: widget.onSubmitted,
      style: AppText.body,
      decoration: InputDecoration(
        hintText: widget.hint,
        errorText: widget.errorText,
        suffixIcon: Semantics(
          button: true,
          label: copy.commonShowPassword,
          toggled: !_obscure,
          child: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: AppIcon(
              _obscure ? AppIcons.eye : AppIcons.eyeOff,
              color: AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Select-style button (`.up-sel`): value or grey placeholder + blue icon.
class AppSelectField extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.placeholder,
    this.value,
    this.icon = AppIcons.calendar,
    this.onTap,
    this.errorText,
  });

  final String placeholder;
  final String? value;
  final String icon;
  final VoidCallback? onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    final select = Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(
          color: errorText == null ? AppColors.controlLine : AppColors.red,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: r,
        onTap: onTap ?? () {},
        child: Container(
          height: AppSizes.controlH,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Row(
            spacing: AppSpacing.s10,
            children: [
              Expanded(
                child: Text(
                  value ?? placeholder,
                  style: AppText.body.copyWith(
                    color: value == null ? AppColors.muted : AppColors.ink,
                  ),
                ),
              ),
              AppIcon(icon, color: AppColors.blue, size: 20),
            ],
          ),
        ),
      ),
    );
    if (errorText == null) return select;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [select, AppErrorText(errorText!)],
    );
  }
}

/// Birth date select that opens the platform date picker.
class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.errorText,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// Defaults to the localized "pick a date".
  final String? placeholder;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return AppSelectField(
      placeholder: placeholder ?? context.l10n.commonPickDate,
      errorText: errorText,
      value: value == null
          ? null
          : ArDate.date(value!, lang: context.languageCode),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime(1995),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// Inline message box (`.up-alert`). [info] = blue variant.
class AppAlert extends StatelessWidget {
  const AppAlert({
    super.key,
    required this.text,
    required this.icon,
    this.info = false,
    this.showIcon = true,
    this.danger = false,
  });

  final String text;
  final String icon;
  final bool info;
  final bool showIcon;

  /// Red variant, used for server errors.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger
        ? AppColors.redInk
        : info
            ? AppColors.navy
            : AppColors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: danger
            ? AppColors.redSoft
            : info
                ? AppColors.blueSoft
                : AppColors.amberSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        spacing: AppSpacing.s10,
        children: [
          if (showIcon) AppIcon(icon, color: fg),
          Expanded(
            child: Text(
              text,
              style: AppText.body.copyWith(
                fontSize: 13.5,
                height: 1.6,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
