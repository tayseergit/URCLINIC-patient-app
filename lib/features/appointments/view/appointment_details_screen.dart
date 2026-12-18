import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../core/l10n/l10n.dart';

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

  static String? _cancelNote(BuildContext context, Appointment a) =>
      switch (a.cancelledBy) {
        CancelledBy.clinic => context.l10n.commonByClinic,
        CancelledBy.you => context.l10n.commonByYou,
        CancelledBy.accountDeletion => context.l10n.commonByDeletion,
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
                AppHeader(title: context.l10n.appointmentsDetails),
                if (a != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  AppCard(
                    child: AppKeyValue([
                      (
                        context.l10n.commonAppointmentNo,
                        '#${context.digits(a.number)}',
                      ),
                      (
                        context.l10n.appointmentsDateTime,
                        ArDate.fullDateTime(
                          a.dateTime,
                          lang: context.languageCode,
                        ),
                      ),
                      if (a.specialty != null)
                        (context.l10n.commonSpecialty, a.specialty!),
                      if (a.doctorName != null)
                        (context.l10n.commonDoctor, a.doctorName!),
                      (context.l10n.commonClinic, a.clinicLabel),
                      (
                        context.l10n.appointmentsStatus,
                        a.status == AppointmentStatus.cancelled
                            ? AppTag(
                                context.l10n.commonCancelledTag,
                                tone: AppTagTone.emergency,
                              )
                            : AppTag(
                                context.l10n.commonConfirmed,
                                tone: AppTagTone.info,
                              ),
                      ),
                      (
                        context.l10n.commonPatient,
                        a.dependantName ?? a.patientName,
                      ),
                    ]),
                  ),
                  if (_cancelNote(context, a) case final note?) ...[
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
