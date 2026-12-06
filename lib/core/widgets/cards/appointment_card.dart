import 'package:flutter/material.dart';

import '../../strings/app_strings.dart';

import '../../../data/models/appointment.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../../utils/ar_date.dart';
import '../app_button.dart';
import '../app_controls.dart';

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
  AppTag? get _topTag {
    if (a.isEmergency) {
      return const AppTag(
        WidgetStrings.emergency,
        tone: AppTagTone.emergency,
        large: true,
      );
    }
    return switch (a.status) {
      AppointmentStatus.confirmed => const AppTag(
        WidgetStrings.confirmed,
        tone: AppTagTone.info,
        large: true,
      ),
      AppointmentStatus.attended => const AppTag(
        WidgetStrings.attended,
        tone: AppTagTone.ok,
        large: true,
      ),
      AppointmentStatus.noShow => const AppTag(
        WidgetStrings.noShow,
        large: true,
      ),
      AppointmentStatus.cancelled => const AppTag(
        WidgetStrings.cancelled,
        tone: AppTagTone.emergency,
        large: true,
      ),
      _ => null,
    };
  }

  /// Emergency status tag under the clinic.
  AppTag? get _emergencyTag => switch (a.status) {
    AppointmentStatus.goToClinic => const AppTag(
      WidgetStrings.goToClinic,
      tone: AppTagTone.emergency,
      large: true,
    ),
    AppointmentStatus.arrived => const AppTag(
      WidgetStrings.arrived,
      tone: AppTagTone.ok,
      large: true,
    ),
    AppointmentStatus.notArrived => const AppTag(
      WidgetStrings.notArrived,
      large: true,
    ),
    _ => null,
  };

  String? get _cancelledByText => switch (a.cancelledBy) {
    CancelledBy.clinic => WidgetStrings.byClinic,
    CancelledBy.you => WidgetStrings.byYou,
    CancelledBy.accountDeletion => WidgetStrings.byDeletion,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final label = WidgetStrings.apptLabel(a.isEmergency, a.number);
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
            ?_topTag,
          ],
        ),
        Text(
          ArDate.fullDateTime(a.dateTime),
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
                WidgetStrings.patient(a.dependantName!),
                style: whoStyle.copyWith(
                  color: AppColors.dependant,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        if (a.isEmergency && _emergencyTag != null) _emergencyTag!,
        if (_cancelledByText != null)
          Text(_cancelledByText!, style: AppText.caption),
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
              WidgetStrings.reason(a.cancelReason!),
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
                      WidgetStrings.cancel,
                      small: true,
                      variant: AppButtonVariant.redOutline,
                      onPressed: onCancel,
                    ),
                  ),
                Expanded(
                  child: AppButton(
                    WidgetStrings.contactUs,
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
