import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/repositories/notification_repository.dart';

enum NotificationsStatus { loading, ready, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.loading,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.offline = false,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  bool get hasUnread => items.any((n) => !n.read);

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    bool? offline,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    hasMore,
    loadingMore,
    offline,
  ];
}

/// G4 notifications: paging, "seen" on open, and "اقرأ الكل".
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo) : super(const NotificationsState()) {
    load();
  }

  final NotificationRepository _repo;

  /// First page, with the shimmer. Also the retry action.
  Future<void> load() async {
    emit(const NotificationsState());
    await _fetchFirstPage();
  }

  /// Pull to refresh: keeps the list on screen while loading.
  Future<void> refresh() => _fetchFirstPage();

  Future<void> _fetchFirstPage() async {
    try {
      final p = await _repo.list();
      if (isClosed) return;
      emit(
        NotificationsState(
          status: NotificationsStatus.ready,
          items: p.items,
          page: p.page,
          hasMore: p.hasMore,
        ),
      );
    } catch (e, s) {
      developer.log('Notifications load failed', error: e, stackTrace: s);
      if (isClosed) return;
      // A failed refresh keeps the list the user already sees.
      if (state.status == NotificationsStatus.ready) return;
      emit(
        NotificationsState(
          status: NotificationsStatus.failure,
          offline: isNetworkError(e),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.status != NotificationsStatus.ready ||
        !state.hasMore ||
        state.loadingMore) {
      return;
    }
    emit(state.copyWith(loadingMore: true));
    try {
      final p = await _repo.list(page: state.page + 1);
      if (isClosed) return;
      emit(
        state.copyWith(
          items: [...state.items, ...p.items],
          page: p.page,
          hasMore: p.hasMore,
          loadingMore: false,
        ),
      );
    } catch (e, s) {
      developer.log('Notifications page failed', error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(loadingMore: false));
    }
  }

  /// Opening a notification marks it as seen. The row updates at once; a
  /// failed request is only logged (it is not worth blocking the tap).
  Future<void> markSeen(int id) async {
    final target = state.items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.read) return;
    emit(state.copyWith(items: _withRead((n) => n.id == id)));
    try {
      await _repo.markSeen(id);
    } catch (e, s) {
      developer.log('Mark seen failed', error: e, stackTrace: s);
    }
  }

  /// "اقرأ الكل": updates the list at once, then reloads if the server
  /// could not mark all of them.
  Future<void> markAllRead() async {
    final unread = [
      for (final n in state.items)
        if (!n.read) n.id,
    ];
    if (unread.isEmpty) return;
    emit(state.copyWith(items: _withRead((_) => true)));
    try {
      await _repo.markAllSeen(unread);
    } catch (e, s) {
      developer.log('Mark all failed', error: e, stackTrace: s);
      await _fetchFirstPage();
    }
  }

  /// Language switch: re-maps the loaded pages, with no request.
  void relocalize(String lang) {
    if (state.status != NotificationsStatus.ready) return;
    final items = _repo.localized(lang);
    if (items != null) emit(state.copyWith(items: items));
  }

  List<AppNotification> _withRead(bool Function(AppNotification) test) => [
    for (final n in state.items) test(n) ? n.copyWith(read: true) : n,
  ];
}
