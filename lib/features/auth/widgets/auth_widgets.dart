import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/l10n/l10n.dart';

/// Blue brand header (`.up-auth`): "URCLINIC" + tagline, optional back.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, this.onBack, this.tagline});

  final VoidCallback? onBack;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s24,
              top + AppSpacing.s24 * 2,
              AppSpacing.s24,
              AppSpacing.s24 + AppSpacing.s12,
            ),
            decoration: const BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.xl),
              ),
            ),
            child: Column(
              spacing: AppSpacing.s6,
              children: [
                Text(
                  copy.commonAppName,
                  textDirection: TextDirection.ltr,
                  style: AppText.title.copyWith(
                    fontSize: 28,
                    color: AppColors.onColor,
                    letterSpacing: 0.5,
                    height: 1.2,
                  ),
                ),
                Text(
                  tagline ?? copy.authTagline,
                  style: AppText.body.copyWith(color: AppColors.onColor),
                ),
              ],
            ),
          ),
          if (onBack != null)
            PositionedDirectional(
              start: AppSpacing.s16,
              top: top + AppSpacing.s16,
              child: AppIconButton(
                icon: AppIcons.back,
                semanticLabel: copy.commonBack,
                onTap: onBack,
              ),
            ),
        ],
      ),
    );
  }
}

/// Round Apple / Google button (`.up-social`).
class SocialButton extends StatelessWidget {
  const SocialButton.apple({super.key, this.onTap})
    : _svg = _apple,
      _isApple = true;
  const SocialButton.google({super.key, this.onTap})
    : _svg = _google,
      _isApple = false;

  final VoidCallback? onTap;
  final String _svg;
  final bool _isApple;

  static const _apple =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path '
      'fill="#14212b" d="M16.4 12.6c0-2.4 2-3.6 2.1-3.7-1.1-1.7-2.9-1.9-3.5-1.9'
      '-1.5-.2-2.9.9-3.7.9-.8 0-1.9-.9-3.2-.8-1.6 0-3.1 1-4 2.4-1.7 3-.4 7.4 1.2'
      ' 9.8.8 1.2 1.8 2.5 3 2.4 1.2 0 1.7-.8 3.1-.8 1.5 0 1.9.8 3.2.8 1.3 0 '
      '2.1-1.2 2.9-2.4.9-1.4 1.3-2.7 1.3-2.8 0 0-2.5-1-2.4-3.9zM14 5.5c.7-.8 '
      '1.1-1.9 1-3-1 0-2.1.7-2.8 1.5-.6.7-1.2 1.8-1 2.9 1.1.1 2.1-.6 2.8-1.4z"/>'
      '</svg>';
  static const _google =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="#4285F4" d="M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5a5.6 5.6'
      ' 0 0 1-2.4 3.6v3h3.9c2.3-2.1 3.5-5.2 3.5-8.8z"/>'
      '<path fill="#34A853" d="M12 24c3.2 0 6-1.1 8-2.9l-3.9-3c-1.1.7-2.4 1.2'
      '-4.1 1.2-3.1 0-5.8-2.1-6.7-5H1.3v3.1A12 12 0 0 0 12 24z"/>'
      '<path fill="#FBBC05" d="M5.3 14.3a7.2 7.2 0 0 1 0-4.6V6.6H1.3a12 12 0 0'
      ' 0 0 10.8l4-3.1z"/>'
      '<path fill="#EA4335" d="M12 4.8c1.8 0 3.3.6 4.6 1.8l3.4-3.4A12 12 0 0 0'
      ' 1.3 6.6l4 3.1c.9-2.9 3.6-4.9 6.7-4.9z"/></svg>';

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final label = _isApple ? copy.authAppleLogin : copy.authGoogleLogin;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.card,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.controlLine, width: 1.5),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap ?? () {},
          child: SizedBox.square(
            dimension: AppSizes.controlH,
            child: Center(child: SvgPicture.string(_svg, width: 22)),
          ),
        ),
      ),
    );
  }
}

/// "أنا أوافق على الشروط والأحكام و سياسة الخصوصية" with tappable links.
class AgreeTermsCheckbox extends StatefulWidget {
  const AgreeTermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    this.agreePrefix,
    this.termsText,
    this.andText,
    this.privacyText,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;
  final String? agreePrefix;
  final String? termsText;
  final String? andText;
  final String? privacyText;

  @override
  State<AgreeTermsCheckbox> createState() => _AgreeTermsCheckboxState();
}

class _AgreeTermsCheckboxState extends State<AgreeTermsCheckbox> {
  late final _terms = TapGestureRecognizer()..onTap = widget.onOpenTerms;
  late final _privacy = TapGestureRecognizer()..onTap = widget.onOpenPrivacy;

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final link = AppText.body.copyWith(
      fontSize: 13.5,
      color: AppColors.blueInk,
      fontWeight: FontWeight.w600,
    );
    return AppCheckbox(
      value: widget.value,
      onChanged: widget.onChanged,
      label: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: widget.agreePrefix ?? copy.authAgreePrefix),
            TextSpan(
              text: widget.termsText ?? copy.commonTerms,
              style: link,
              recognizer: _terms,
            ),
            TextSpan(text: widget.andText ?? copy.authAnd),
            TextSpan(
              text: widget.privacyText ?? copy.commonPrivacy,
              style: link,
              recognizer: _privacy,
            ),
          ],
        ),
      ),
    );
  }
}

/// Six OTP boxes (`.up-otp`), LTR.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.onChanged,
    this.code = '',
    this.hasError = false,
    this.length = 6,
  });

  final ValueChanged<String> onChanged;

  /// Code held by the owner. Going from non-empty to empty clears the boxes.
  final String code;

  /// Red boxes after the server rejected the code.
  final bool hasError;
  final int length;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a reset by the owner (e.g. after resend) clears the boxes; normal
    // typing is never overwritten.
    final wasReset = oldWidget.code.isNotEmpty && widget.code.isEmpty;
    if (wasReset) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final boxWidth = widget.length >= 6 ? 42.0 : 52.0;
    final gap = widget.length >= 6 ? AppSpacing.s6 : AppSpacing.s10;
    final showArabicDigits =
        Localizations.localeOf(context).languageCode == 'ar';
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Invisible field that receives the keyboard input.
          Opacity(
            opacity: 0,
            child: SizedBox(
              width: 1,
              height: 1,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: widget.length,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) {
                  setState(() {});
                  widget.onChanged(v);
                },
              ),
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: gap,
              children: [
                for (var i = 0; i < widget.length; i++)
                  _box(
                    i < code.length
                        ? showArabicDigits
                              ? code[i].arDigits
                              : code[i]
                        : '',
                    active: _focus.hasFocus && i == code.length,
                    error: widget.hasError,
                    width: boxWidth,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(
    String digit, {
    required bool active,
    required bool error,
    required double width,
  }) {
    return Container(
      width: width,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: error
              ? AppColors.red
              : active
              ? AppColors.blue
              : AppColors.controlLine,
          width: active ? 2 : 1.5,
        ),
      ),
      child: Text(
        digit,
        style: AppText.title.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
