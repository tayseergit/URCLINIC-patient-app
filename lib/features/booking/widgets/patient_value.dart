import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../data/models/booking.dart';

/// "المريض" value: name, plus relation tag for a dependant.
class PatientValue extends StatelessWidget {
  const PatientValue({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final dep = draft.dependant;
    final name = Text(
      dep?.displayName ?? draft.patientName,
      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
    );
    if (dep == null) return name;
    return Wrap(
      spacing: AppSpacing.s6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        name,
        AppTag(
          dep.relationship.label(context.l10n),
          tone: AppTagTone.dependant,
        ),
      ],
    );
  }
}
