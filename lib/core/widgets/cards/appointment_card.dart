import 'package:flutter/material.dart';

import '../../../data/models/appointment.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../../utils/ar_date.dart';
import '../app_button.dart';
import '../app_controls.dart';
import '../../l10n/l10n.dart';

/// Appointment card (`.up-appt`) as in G1 (upcoming / completed / cancelled).
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onCancel,
    this.onContact,
    this.onTap,
  });

  final Appointment appointment;
  final VoidCallback? onCancel;
  final VoidCallback? onContact;
  final VoidCallback? onTap;

  Appointment get a => appointment;

  Color get _bar {
    if (a.status == AppointmentStatus.cancelled || a.isEmergency) {
      return AppColors.red;
    }
    return switch (a.status) {
      AppointmentStatus.attended => AppColors.green,
      AppointmentStatus.noShow => AppColors.controlLine,
      _ => AppColors.blue,
    };
  }

  /// Tag at the top end.
  AppTag? _topTag(BuildContext context) {
    if (a.isEmergency) {
      return AppTag(
        context.l10n.widgetEmergency,
        tone: AppTagTone.emergency,
        large: true,
      );
    }
    return switch (a.status) {
      AppointmentStatus.confirmed => AppTag(
        context.l10n.commonConfirmed,
        tone: AppTagTone.info,
        large: true,
      ),
      AppointmentStatus.attended => AppTag(
        context.l10n.widgetAttended,
        tone: AppTagTone.ok,
        large: true,
      ),
      AppointmentStatus.noShow => AppTag(
        context.l10n.widgetNoShow,
        large: true,
      ),
      AppointmentStatus.cancelled => AppTag(
        context.l10n.commonCancelledTag,
        tone: AppTagTone.emergency,
        large: true,
      ),
      _ => null,
    };
  }

  /// Emergency status tag under the clinic.
  AppTag? _emergencyTag(BuildContext context) => switch (a.status) {
    AppointmentStatus.goToClinic => AppTag(
      context.l10n.commonGoToClinic,
      tone: AppTagTone.emergency,
      large: true,
    ),
    AppointmentStatus.arrived => AppTag(
      context.l10n.widgetArrived,
      tone: AppTagTone.ok,
      large: true,
    ),
    AppointmentStatus.notArrived => AppTag(
      context.l10n.widgetNotArrived,
      large: true,
    ),
    AppointmentStatus.cancelled => AppTag(
      context.l10n.commonCancelledTag,
      tone: AppTagTone.emergency,
      large: true,
    ),
    _ => null,
  };

  String? _cancelledByText(BuildContext context) => switch (a.cancelledBy) {
    CancelledBy.clinic => context.l10n.commonByClinic,
    CancelledBy.you => context.l10n.commonByYou,
    CancelledBy.accountDeletion => context.l10n.commonByDeletion,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final label = (a.isEmergency
        ? context.l10n.widgetBookingLabel(context.digits(a.number))
        : context.l10n.commonApptHash(context.digits(a.number)));
    final whoStyle = AppText.body.copyWith(
      fontSize: 13.5,
      color: AppColors.inkSoft,
    );
    final upcoming = a.status == AppointmentStatus.confirmed;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s10,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppText.caption)),
            ?_topTag(context),
          ],
        ),
        Text(
          ArDate.fullDateTime(a.dateTime, lang: context.languageCode),
          style: AppText.h2.copyWith(fontWeight: FontWeight.w600),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s2,
          children: [
            if (a.doctorName != null) Text(a.doctorName!, style: whoStyle),
            Text(a.clinicLabel, style: whoStyle),
            if (a.dependantName != null)
              Text(
                context.l10n.widgetPatientLine(a.dependantName!),
                style: whoStyle.copyWith(
                  color: AppColors.dependant,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        if (a.isEmergency && _emergencyTag(context) != null)
          _emergencyTag(context)!,
        if (_cancelledByText(context) != null)
          Text(_cancelledByText(context)!, style: AppText.caption),
        if (a.cancelReason != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s10,
            ),
            decoration: BoxDecoration(
              color: AppColors.redSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              context.l10n.widgetReasonLine(a.cancelReason!),
              style: AppText.body.copyWith(
                fontSize: 13,
                height: 1.65,
                color: AppColors.redInk,
              ),
            ),
          ),
        // Emergency bookings have no actions in the demo.
        if (!a.isEmergency)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: Row(
              spacing: AppSpacing.s8,
              children: [
                if (upcoming)
                  Expanded(
                    child: AppButton(
                      context.l10n.widgetCancel,
                      small: true,
                      variant: AppButtonVariant.redOutline,
                      onPressed: onCancel,
                    ),
                  ),
                Expanded(
                  child: AppButton(
                    context.l10n.commonContactUs,
                    small: true,
                    variant: AppButtonVariant.ghost,
                    onPressed: onContact,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    final r = BorderRadius.circular(AppRadius.lg);
    return Material(
      color: AppColors.card,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s24,
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
              ),
              child: body,
            ),
            PositionedDirectional(
              start: 10,
              top: 18,
              bottom: 18,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: _bar,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
