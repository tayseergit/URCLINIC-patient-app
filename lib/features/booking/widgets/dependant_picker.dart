import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../data/models/patient.dart';

/// Dependant radio list (`.up-who` / `.up-opt`) + "إضافة مريض جديد".
class DependantPicker extends StatelessWidget {
  const DependantPicker({
    super.key,
    required this.dependants,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  final List<Dependant> dependants;
  final Dependant? selected;
  final ValueChanged<Dependant> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        for (final d in dependants)
          AppOption(
            label: d.displayName,
            selected: d == selected,
            onTap: () => onSelect(d),
            trailing: AppTag(
              d.relationship.label(context.l10n),
              tone: AppTagTone.dependant,
            ),
          ),
        AppAddButton(context.l10n.bookingAddPatient, onPressed: onAdd),
      ],
    );
  }
}
