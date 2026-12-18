import '../../data/models/patient.dart';
import '../../l10n/app_localizations.dart';

extension RelationshipLabel on Relationship {
  /// "ابن أو ابنة", "أب أو أم", ... in the app language.
  String label(AppLocalizations l10n) => switch (this) {
    Relationship.parent => l10n.relationParent,
    Relationship.sibling => l10n.relationSibling,
    Relationship.child => l10n.relationChild,
    Relationship.other => l10n.relationOther,
  };
}
