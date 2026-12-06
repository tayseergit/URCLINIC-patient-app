import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';

class AppointmentDetailsCubit extends Cubit<Appointment?> {
  AppointmentDetailsCubit(AppointmentRepository repo, int number)
    : super(null) {
    repo.byNumber(number).then((a) {
      if (!isClosed) emit(a);
    });
  }
}

/// G3 "تفاصيل الموعد" (G3-Confirmed / G3-YouCancelled), opened from
/// notifications.
class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({super.key, required this.number});

  final int number;

  static String? _cancelNote(Appointment a) => switch (a.cancelledBy) {
    CancelledBy.clinic => AppointmentsStrings.byClinic,
    CancelledBy.you => AppointmentsStrings.byYou,
    CancelledBy.accountDeletion => AppointmentsStrings.byDeletion,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          AppointmentDetailsCubit(c.read<AppointmentRepository>(), number),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<AppointmentDetailsCubit, Appointment?>(
            builder: (context, a) => ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                const AppHeader(title: AppointmentsStrings.details),
                if (a != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  AppCard(
                    child: AppKeyValue([
                      (AppointmentsStrings.number, '#${a.number.arDigits}'),
                      (
                        AppointmentsStrings.dateTime,
                        ArDate.fullDateTime(a.dateTime),
                      ),
                      if (a.specialty != null)
                        (AppointmentsStrings.specialty, a.specialty!),
                      if (a.doctorName != null)
                        (AppointmentsStrings.doctor, a.doctorName!),
                      (AppointmentsStrings.clinic, a.clinicLabel),
                      (
                        AppointmentsStrings.status,
                        a.status == AppointmentStatus.cancelled
                            ? const AppTag(
                                AppointmentsStrings.cancelledTag,
                                tone: AppTagTone.emergency,
                              )
                            : const AppTag(
                                AppointmentsStrings.confirmed,
                                tone: AppTagTone.info,
                              ),
                      ),
                      (
                        AppointmentsStrings.patient,
                        a.dependantName ?? a.patientName,
                      ),
                    ]),
                  ),
                  if (_cancelNote(a) case final note?) ...[
                    const SizedBox(height: AppSpacing.s16),
                    Text(note, style: AppText.caption.copyWith(fontSize: 13.5)),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
