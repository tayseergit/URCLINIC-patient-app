import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/l10n/l10n.dart';

/// Greeting line with the map and notifications buttons.
class HomeGreeting extends StatelessWidget {
  const HomeGreeting({
    super.key,
    required this.greeting,
    required this.name,
    required this.unread,
  });

  final String greeting;
  final String name;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppText.body.copyWith(color: AppColors.muted),
              ),
              Text(
                context.l10n.homeHello(name),
                style: AppText.title.copyWith(fontSize: 28, height: 1.25),
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: AppIcons.map,
          semanticLabel: context.l10n.commonMap,
          size: 46,
          background: AppColors.card,
          color: AppColors.navy,
          onTap: () => context.push(AppRoutes.map),
        ),
        AppIconButton(
          icon: AppIcons.bellHome,
          semanticLabel: unread
              ? context.l10n.homeNotificationsNew
              : context.l10n.commonNotifications,
          size: 46,
          background: AppColors.card,
          color: AppColors.navy,
          showDot: unread,
          onTap: () => context.push(AppRoutes.notifications),
        ),
      ],
    );
  }
}
