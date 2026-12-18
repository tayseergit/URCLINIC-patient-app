import 'package:flutter/widgets.dart';

import '../../../core/l10n/l10n.dart';
import '../cubit/offers_cubit.dart';

extension OffersSortLabel on OffersSort {
  /// Localized B6 sort name.
  String label(BuildContext context) => switch (this) {
    OffersSort.highest => context.l10n.offersSortHighest,
    OffersSort.lowest => context.l10n.offersSortLowest,
    OffersSort.soonest => context.l10n.offersSortSoonest,
  };
}
