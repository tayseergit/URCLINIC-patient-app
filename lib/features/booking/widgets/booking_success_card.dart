import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import 'patient_value.dart';

/// E5 rows: patient, clinic, doctor, specialty, date, time, address, number.
class BookingSuccessCard extends StatelessWidget {
  const BookingSuccessCard({
    super.key,
    required this.draft,
    required this.number,
  });

  final BookingDraft draft;
  final int number;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppKeyValue([
        (context.l10n.commonPatient, PatientValue(draft: draft)),
        (context.l10n.commonClinic, draft.clinic.label),
        (context.l10n.commonDoctor, draft.doctor.name),
        (context.l10n.commonSpecialty, draft.department),
        (
          context.l10n.bookingDate,
          ArDate.fullDate(draft.dateTime, lang: context.languageCode),
        ),
        (
          context.l10n.commonTime,
          ArDate.time(draft.dateTime, lang: context.languageCode),
        ),
        (context.l10n.commonAddress, draft.clinic.address ?? ''),
        (context.l10n.commonAppointmentNo, '#${context.digits(number)}'),
      ]),
    );
  }
}
