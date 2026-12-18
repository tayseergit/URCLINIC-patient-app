import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../core/l10n/l10n.dart';

/// G4 notifications + "اقرأ الكل".
class NotificationsCubit extends Cubit<List<AppNotification>> {
  NotificationsCubit(this._repo) : super(const []) {
    _load();
  }

  final NotificationRepository _repo;

  Future<void> _load() async {
    final items = await _repo.list();
    if (!isClosed) emit(items);
  }

  Future<void> markAllRead() async {
    await _repo.markAllRead();
    await _load();
  }
}

/// G4-Notifications / G4-AllRead.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  /// Opens the notification's screen, like the demo links. The admin
  /// notification goes to the home tab.
  static void _open(BuildContext context, AppNotification n) {
    final link = n.deepLink;
    if (link == null) return;
    link == AppRoutes.home ? context.go(link) : context.push(link);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => NotificationsCubit(c.read<NotificationRepository>()),
      child: BlocBuilder<NotificationsCubit, List<AppNotification>>(
        builder: (context, items) => Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                AppHeader(
                  title: context.l10n.commonNotifications,
                  trailing: AppLink(
                    context.l10n.notificationsReadAll,
                    onTap: context.read<NotificationsCubit>().markAllRead,
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                if (items.isNotEmpty)
                  // `.up-list` whose rows bleed to the edges (unread tint).
                  Material(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              indent: AppSpacing.s14,
                              endIndent: AppSpacing.s14,
                              color: AppColors.divider,
                            ),
                          _NotificationRow(
                            n: items[i],
                            onTap: items[i].deepLink == null
                                ? null
                                : () => _open(context, items[i]),
                          ),
                        ],
                      ],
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

/// `.up-notif`: unread rows are tinted with a blue dot.
class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.n, this.onTap});

  final AppNotification n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
                      n.title,
                      style: AppText.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      n.body,
                      style: AppText.body.copyWith(
                        fontSize: 13,
                        height: 1.65,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    Text(n.ago, style: AppText.caption),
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
