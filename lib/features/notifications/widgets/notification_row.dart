import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../data/models/app_notification.dart';
import 'notification_texts.dart';

/// `.up-notif`: unread rows are tinted with a blue dot.
class NotificationRow extends StatelessWidget {
  const NotificationRow({super.key, required this.n, this.onTap});

  final AppNotification n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = n.bodyOf(l10n);
    return Material(
      color: n.read ? Colors.transparent : AppColors.blueSoft,
      child: InkWell(
        onTap: onTap ?? () {},
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s12,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 7),
                decoration: BoxDecoration(
                  color: n.read ? Colors.transparent : AppColors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(
                      n.titleOf(l10n),
                      style: AppText.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (body.isNotEmpty)
                      Text(
                        body,
                        style: AppText.body.copyWith(
                          fontSize: 13,
                          height: 1.65,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    Text(n.agoText(l10n), style: AppText.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
