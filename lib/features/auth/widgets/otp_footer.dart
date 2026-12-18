import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';

/// Under the code boxes: the rejected-code message, then either the resend
/// countdown or the resend link once the countdown is over.
class OtpFooter extends StatelessWidget {
  const OtpFooter({
    super.key,
    required this.secondsLeft,
    required this.codeRejected,
    required this.busy,
    required this.onResend,
  });

  final int secondsLeft;
  final bool codeRejected;
  final bool busy;
  final VoidCallback onResend;

  String _countdown(BuildContext context) {
    final time =
        '${secondsLeft ~/ 60}:${(secondsLeft % 60).toString().padLeft(2, '0')}';
    return context.isArabic ? time.arDigits : time;
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return Column(
      spacing: AppSpacing.s8,
      children: [
        if (codeRejected)
          Text(
            copy.errorsInvalidCode,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(fontSize: 13, color: AppColors.red),
          ),
        if (secondsLeft > 0)
          Text(
            copy.authResendCountdown(_countdown(context)),
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(fontSize: 13),
          )
        else
          TextButton(
            onPressed: busy ? null : onResend,
            child: Text(copy.authResendCode),
          ),
      ],
    );
  }
}
