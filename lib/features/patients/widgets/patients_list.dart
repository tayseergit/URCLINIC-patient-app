import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/patient.dart';

/// The dependants as rows (→ H6) and the "إضافة مريض" button (→ H5).
/// [onChanged] runs when the opened screen saved something.
class PatientsList extends StatelessWidget {
  const PatientsList({super.key, required this.items, required this.onChanged});

  final List<Dependant> items;
  final VoidCallback onChanged;

  Future<void> _open(BuildContext context, String route) async {
    final saved = await context.push<bool>(route);
    if (saved == true) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        if (items.isNotEmpty)
          AppList(
            children: [
              for (final d in items)
                AppListItem(
                  title: d.displayName,
                  icon: AppIcons.user,
                  trailing: AppTag(
                    d.relationship.label(context.l10n),
                    tone: AppTagTone.dependant,
                  ),
                  onTap: () =>
                      _open(context, '${AppRoutes.patientData}?id=${d.id}'),
                ),
            ],
          ),
        AppButton(
          context.l10n.profileAddPatient,
          icon: AppIcons.plus,
          onPressed: () => _open(context, AppRoutes.addPatient),
        ),
      ],
    );
  }
}
