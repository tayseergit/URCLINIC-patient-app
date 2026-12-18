import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';

/// F3 rows: number, type, booking time, patient, clinic, status.
class EmergencySuccessCard extends StatelessWidget {
  const EmergencySuccessCard({
    super.key,
    required this.draft,
    required this.receipt,
  });

  final EmergencyDraft draft;
  final EmergencyReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppKeyValue([
        (context.l10n.emergencyNumber, '#${context.digits(receipt.number)}'),
        (
          context.l10n.emergencyType,
          AppTag(context.l10n.commonEmergency, tone: AppTagTone.emergency),
        ),
        (
          context.l10n.emergencyBookedAt,
          ArDate.fullDateTime(receipt.createdAt, lang: context.languageCode),
        ),
        (
          context.l10n.commonPatient,
          draft.dependant?.displayName ?? draft.patientName,
        ),
        (context.l10n.emergencyClinicName, draft.clinic.label),
        (
          context.l10n.emergencyStatus,
          AppTag(context.l10n.commonGoToClinic, tone: AppTagTone.emergency),
        ),
      ]),
    );
  }
}
