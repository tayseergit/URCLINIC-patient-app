import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import 'patient_value.dart';

/// E4 rows: date, time, department, doctor, clinic, area, patient.
class BookingSummaryCard extends StatelessWidget {
  const BookingSummaryCard({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppKeyValue([
        (
          context.l10n.bookingDate,
          ArDate.fullDate(draft.dateTime, lang: context.languageCode),
        ),
        (
          context.l10n.commonTime,
          ArDate.time(draft.dateTime, lang: context.languageCode),
        ),
        (context.l10n.bookingDepartment, draft.department),
        (context.l10n.commonDoctor, draft.doctor.name),
        (context.l10n.commonClinic, draft.clinic.label),
        (context.l10n.bookingArea, draft.clinic.area ?? ''),
        (context.l10n.commonPatient, PatientValue(draft: draft)),
      ]),
    );
  }
}
