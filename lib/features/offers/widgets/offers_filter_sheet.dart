import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_overlays.dart';
import '../cubit/offers_cubit.dart';
import '../../../core/l10n/l10n.dart';

/// Opens the B5 offers filter. Returns the filter to apply, or null.
Future<OffersFilter?> showOffersFilterSheet(
  BuildContext context, {
  required OffersState state,
  required int Function(OffersFilter) countFor,
}) {
  final key = GlobalKey<_OffersFilterBodyState>();
  return showAppSheet<OffersFilter>(
    context,
    title: context.l10n.offersFilterTitle,
    trailing: (_) => AppLink(
      context.l10n.homeClear,
      fontSize: 15,
      onTap: () => key.currentState?.clear(),
    ),
    builder: (_) =>
        _OffersFilterBody(key: key, state: state, countFor: countFor),
  );
}

enum _Group { clinic, specialty, service }

class _OffersFilterBody extends StatefulWidget {
  const _OffersFilterBody({
    super.key,
    required this.state,
    required this.countFor,
  });

  final OffersState state;
  final int Function(OffersFilter) countFor;

  @override
  State<_OffersFilterBody> createState() => _OffersFilterBodyState();
}

class _OffersFilterBodyState extends State<_OffersFilterBody> {
  late OffersFilter _draft = widget.state.filter;
  _Group? _open;
  String _query = '';

  void clear() => setState(() => _draft = const OffersFilter());

  Set<String> _selected(_Group g) => switch (g) {
    _Group.clinic => _draft.clinics,
    _Group.specialty => _draft.specialties,
    _Group.service => _draft.services,
  };

  void _toggle(_Group g, String v, bool on) {
    final set = {..._selected(g)};
    on ? set.add(v) : set.remove(v);
    setState(() {
      _draft = switch (g) {
        _Group.clinic => _draft.copyWith(clinics: set),
        _Group.specialty => _draft.copyWith(specialties: set),
        _Group.service => _draft.copyWith(services: set),
      };
    });
  }

  Widget _group(_Group g, String title, String hint, List<String> options) {
    final selected = _selected(g);
    final shown = options
        .where((o) => _query.isEmpty || o.contains(_query))
        .toList();
    return AppAccordion(
      title: title,
      count: selected.length,
      expanded: _open == g,
      onToggle: () => setState(() {
        _open = _open == g ? null : g;
        _query = '';
      }),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s2,
        children: [
          AppMiniSearch(
            hint: hint,
            onChanged: (q) => setState(() => _query = q.trim()),
          ),
          for (final o in shown)
            AppCheckRow(
              label: o,
              checked: selected.contains(o),
              onChanged: (on) => _toggle(g, o, on),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              _group(
                _Group.clinic,
                context.l10n.commonClinic,
                context.l10n.commonClinicHint,
                s.clinicOptions,
              ),
              _group(
                _Group.specialty,
                context.l10n.commonSpecialties,
                context.l10n.commonSpecialtyHint,
                s.specialtyOptions,
              ),
              _group(
                _Group.service,
                context.l10n.commonServices,
                context.l10n.commonServiceHint,
                s.serviceOptions,
              ),
            ],
          ),
          AppButton(
            context.l10n.homeShowResults(
              context.digits(widget.countFor(_draft)),
            ),
            onPressed: () => Navigator.pop(context, _draft),
          ),
        ],
      ),
    );
  }
}
