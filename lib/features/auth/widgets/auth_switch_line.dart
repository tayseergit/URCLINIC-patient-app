
import 'package:flutter/material.dart';
import 'package:urclinic_patient_app/core/widgets/app_button.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import 'auth_widgets.dart';

class AuthSwitchLine extends StatelessWidget {
  const AuthSwitchLine({
    super.key,
    this.prompt,
    required this.action,
    required this.onTap,
  });

  final String? prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (prompt != null)
          Text(
            '$prompt ',
            style: AppText.body.copyWith(
              fontSize: 13.5,
              color: AppColors.inkSoft,
            ),
          ),
        AppLink(
          action,
          fontSize: 13.5,
          onTap: onTap,
        ),
      ],
    );
  }
}
