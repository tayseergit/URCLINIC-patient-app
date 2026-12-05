import 'package:flutter/material.dart';

import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Round icon button (`.up-ibtn`): 42px, blue-soft.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.semanticLabel,
    this.background = AppColors.blueSoft,
    this.color = AppColors.blueInk,
    this.size = AppSizes.iconBtn,
    this.showDot = false,
  });

  final String icon;

  /// Null = no action (button still looks enabled, like the demo).
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Color background;
  final Color color;
  final double size;

  /// Red unread dot (`.up-ibtn .dot`).
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap ?? () {},
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(icon, color: color),
                if (showDot)
                  PositionedDirectional(
                    top: 9,
                    end: 10,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: background, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen header (`.up-hd`): back button + title, optional trailing.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.onBack,
    this.showBack = true,
    this.trailing,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;
  final bool showBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          if (showBack)
            AppIconButton(
              icon: AppIcons.back,
              semanticLabel: AppStrings.back,
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          Expanded(child: Text(title, style: AppText.header)),
          ?trailing,
        ],
      ),
    );
  }
}
