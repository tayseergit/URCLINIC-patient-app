import 'package:flutter/widgets.dart';

import '../../../core/l10n/l10n.dart';
import '../cubit/search_cubit.dart';

/// Localized text of a C1 chip (data values are shown as they are).
String searchChipLabel(BuildContext context, SearchChip chip) {
  final l10n = context.l10n;
  return switch (chip.kind) {
    SearchChipKind.emergency => l10n.commonEmergency,
    SearchChipKind.discounts => l10n.commonDiscounts,
    SearchChipKind.gender =>
      chip.value == 'male' ? l10n.searchDoctor : l10n.searchFemale,
    _ => chip.value ?? '',
  };
}
