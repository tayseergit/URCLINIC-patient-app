import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import '../l10n/l10n.dart';

/// Labeled form field wrapper (`.up-f`): label (with red * when required)
/// above [child].
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (required)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.red),
                ),
            ],
          ),
          style: AppText.label,
        ),
        child,
      ],
    );
  }
}

/// Red message under a field (same look as the [InputDecoration] error text).
/// For controls that are not a [TextFormField]: phone, date, gender, terms.
class AppErrorText extends StatelessWidget {
  const AppErrorText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.s16,
      top: AppSpacing.s6,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: AppColors.red),
    ),
  );
}

/// Text input styled as `.up-f input` (theme handles borders).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.hint,
    this.keyboardType,
    this.obscure = false,
    this.maxLines = 1,
    this.maxLength,
    this.ltr = false,
    this.suffix,
    this.onChanged,
    this.errorText,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscure;
  final int maxLines;
  final int? maxLength;

  /// Email / password fields are typed left-to-right.
  final bool ltr;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      keyboardType: keyboardType,
      obscureText: obscure,
      maxLines: obscure ? 1 : maxLines,
      minLines: maxLines > 1 ? maxLines : null,
      maxLength: maxLength,
      onChanged: onChanged,
      textDirection: ltr ? TextDirection.ltr : null,
      // LTR text stays on the reading side of an RTL form (`.up-ltr`).
      textAlign: ltr && Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      style: AppText.body,
      decoration: InputDecoration(
        hintText: hint,
        errorText: errorText,
        suffixIcon: suffix,
        counterText: '',
      ),
    );
  }
}

/// Kuwait phone field (`.up-tel`): flag + "+٩٦٥" then the number, LTR.
class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    this.controller,
    this.initialValue,
    this.errorText,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final box = Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: AppSizes.controlH,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: errorText == null ? AppColors.controlLine : AppColors.red,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.only(
                left: AppSpacing.s14,
                right: AppSpacing.s12,
              ),
              decoration: const BoxDecoration(
                border: Border(
                  right: BorderSide(color: AppColors.divider, width: 1.5),
                ),
              ),
              child: Row(
                spacing: AppSpacing.s8,
                children: [
                  const KuwaitFlag(),
                  Text(
                    context.l10n.widgetKuwaitCode,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: controller,
                initialValue: controller == null ? initialValue : null,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: AppText.body,
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.s14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (errorText == null) return box;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [box, AppErrorText(errorText!)],
    );
  }
}

/// `.up-flag` (24x16).
class KuwaitFlag extends StatelessWidget {
  const KuwaitFlag({super.key});

  static const _svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 16">'
      '<rect width="24" height="5.4" fill="#007a3d"/>'
      '<rect y="5.3" width="24" height="5.4" fill="#fff"/>'
      '<rect y="10.6" width="24" height="5.4" fill="#ce1126"/>'
      '<path d="M0 0l6 5.3v5.4L0 16z" fill="#000"/></svg>';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SvgPicture.string(_svg, width: 24, height: 16),
    );
  }
}

/// UK flag for the "English" language row (I1).
class UkFlag extends StatelessWidget {
  const UkFlag({super.key});

  static const _svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 16">'
      '<rect width="24" height="16" fill="#012169"/>'
      '<path d="M0 0l24 16M24 0L0 16" stroke="#fff" stroke-width="3.2"/>'
      '<path d="M0 0l24 16M24 0L0 16" stroke="#c8102e" stroke-width="1.2"/>'
      '<path d="M12 0v16M0 8h24" stroke="#fff" stroke-width="5"/>'
      '<path d="M12 0v16M0 8h24" stroke="#c8102e" stroke-width="3"/></svg>';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SvgPicture.string(_svg, width: 24, height: 16),
    );
  }
}
