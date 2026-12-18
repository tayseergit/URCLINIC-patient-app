import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';

/// F2 rows: type, time (now), clinic, area, patient.
class EmergencySummaryCard extends StatelessWidget {
  const EmergencySummaryCard({super.key, required this.draft});

  final EmergencyDraft draft;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppKeyValue([
        (
          context.l10n.emergencyType,
          AppTag(context.l10n.commonEmergency, tone: AppTagTone.emergency),
        ),
        (context.l10n.commonTime, context.l10n.emergencyNow),
        (context.l10n.commonClinic, draft.clinic.label),
        (context.l10n.bookingArea, draft.clinic.area ?? ''),
        (
          context.l10n.commonPatient,
          draft.dependant?.displayName ?? draft.patientName,
        ),
      ]),
    );
  }
}
