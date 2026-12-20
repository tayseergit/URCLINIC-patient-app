import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_header.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/repositories/notification_repository.dart';
import '../cubit/notifications_cubit.dart';
import '../widgets/notification_row.dart';
import '../widgets/notifications_empty.dart';
import '../widgets/notifications_skeleton.dart';

/// G4-Notifications / G4-AllRead.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => NotificationsCubit(c.read<NotificationRepository>()),
      child: BlocListener<AppLocaleCubit, Locale>(
        listenWhen: (a, b) => a.languageCode != b.languageCode,
        listener: (context, locale) =>
            context.read<NotificationsCubit>().relocalize(locale.languageCode),
        child: const _NotificationsView(),
      ),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  /// Marks the notification as seen, then opens its screen. The admin
  /// notification goes to the home tab.
  static void _open(BuildContext context, AppNotification n) {
    context.read<NotificationsCubit>().markSeen(n.id);
    final link = n.deepLink;
    if (link == null) return;
    link == AppRoutes.home ? context.go(link) : context.push(link);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsCubit>();
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, s) => NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 200) cubit.loadMore();
              return false;
            },
            child: RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.s16),
                children: [
                  AppHeader(
                    title: context.l10n.commonNotifications,
                    trailing: AppLink(
                      context.l10n.notificationsReadAll,
                      onTap: cubit.markAllRead,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  switch (s.status) {
                    NotificationsStatus.loading =>
                      const NotificationsSkeleton(),
                    NotificationsStatus.failure => AppErrorView(
                      offline: s.offline,
                      onRetry: cubit.load,
                    ),
                    NotificationsStatus.ready when s.items.isEmpty =>
                      const NotificationsEmpty(),
                    NotificationsStatus.ready => _List(items: s.items),
                  },
                  if (s.loadingMore)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.s16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.up-list` whose rows bleed to the edges (unread tint).
class _List extends StatelessWidget {
  const _List({required this.items});

  final List<AppNotification> items;

  @override
  Widget build(BuildContext context) {
    return Material(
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
            NotificationRow(
              n: items[i],
              onTap: () => _NotificationsView._open(context, items[i]),
            ),
          ],
        ],
      ),
    );
  }
}
