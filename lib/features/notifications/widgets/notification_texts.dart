import '../../../core/l10n/l10n.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../data/models/app_notification.dart';

/// Texts of a notification that come from the ARB files, not the server.
extension NotificationTexts on AppNotification {
  /// The server title, or the default one of [type].
  String titleOf(AppLocalizations l10n) =>
      (title?.isNotEmpty ?? false) ? title! : switch (type) {
        NotificationType.bookingConfirmed => l10n.notificationsTitleBooking,
        NotificationType.reminder2h => l10n.notificationsTitleReminder2h,
        NotificationType.reminder24h => l10n.notificationsTitleReminder24h,
        NotificationType.clinicCancelled ||
        NotificationType.cancelled ||
        NotificationType.accountDeletion => l10n.notificationsTitleCancelled,
        NotificationType.admin ||
        NotificationType.unknown => l10n.commonNotifications,
      };

  /// The server body, or one built from the appointment number and time.
  String bodyOf(AppLocalizations l10n) {
    if (body.isNotEmpty) return body;
    final number = appointmentNumber;
    final at = appointmentAt;
    if (number == null || at == null) return '';
    final lang = l10n.localeName;
    final n = lang == 'ar' ? '$number'.arDigits : '$number';
    final date = ArDate.weekdayDayMonth(at, lang: lang);
    final time = ArDate.time(at, lang: lang);
    return switch (type) {
      NotificationType.bookingConfirmed => l10n.notificationsBodyBooking(
        n,
        date,
        time,
      ),
      NotificationType.cancelled ||
      NotificationType.clinicCancelled => l10n.notificationsBodyCancelled(
        n,
        date,
        time,
      ),
      NotificationType.reminder2h ||
      NotificationType.reminder24h => l10n.notificationsBodyReminder(
        date,
        time,
      ),
      _ => '',
    };
  }

  /// "قبل ٣ دقائق" (Arabic digits in the Arabic UI).
  String agoText(AppLocalizations l10n, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(createdAt);
    final text = diff.inMinutes < 1
        ? l10n.notificationsAgoNow
        : diff.inHours < 1
        ? l10n.notificationsAgoMinutes(diff.inMinutes)
        : diff.inDays < 1
        ? l10n.notificationsAgoHours(diff.inHours)
        : l10n.notificationsAgoDays(diff.inDays);
    return l10n.localeName == 'ar' ? text.arDigits : text;
  }
}
