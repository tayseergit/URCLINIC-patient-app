import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/models/home_feed.dart';
import '../../../core/l10n/l10n.dart';

/// Opens the C2 search filter. Returns the filter to apply, or null.
Future<SearchFilter?> showSearchFilterSheet(
  BuildContext context, {
  required SearchFilter initial,
  required SearchFilterOptions options,
  required int Function(SearchFilter) countFor,
}) {
  final key = GlobalKey<_SearchFilterBodyState>();
  return showAppSheet<SearchFilter>(
    context,
    title: context.l10n.commonFilter,
    trailing: (_) => AppLink(
      context.l10n.homeClear,
      fontSize: 15,
      onTap: () => key.currentState?.clear(),
    ),
    builder: (_) => _SearchFilterBody(
      key: key,
      initial: initial,
      options: options,
      countFor: countFor,
    ),
  );
}

enum _Group { specialty, clinic, service, insurance }

class _SearchFilterBody extends StatefulWidget {
  const _SearchFilterBody({
    super.key,
    required this.initial,
    required this.options,
    required this.countFor,
  });

  final SearchFilter initial;
  final SearchFilterOptions options;
  final int Function(SearchFilter) countFor;

  @override
  State<_SearchFilterBody> createState() => _SearchFilterBodyState();
}

class _SearchFilterBodyState extends State<_SearchFilterBody> {
  late SearchFilter _draft = widget.initial;
  _Group? _open;
  String _query = '';

  void clear() => setState(() => _draft = const SearchFilter());

  Set<String> _selected(_Group g) => switch (g) {
    _Group.specialty => _draft.specialties,
    _Group.clinic => _draft.clinics,
    _Group.service => _draft.services,
    _Group.insurance => _draft.insurers,
  };

  void _toggle(_Group g, String v, bool on) {
    final set = {..._selected(g)};
    on ? set.add(v) : set.remove(v);
    setState(() {
      _draft = switch (g) {
        _Group.specialty => _draft.copyWith(specialties: set),
        _Group.clinic => _draft.copyWith(clinics: set),
        _Group.service => _draft.copyWith(services: set),
        _Group.insurance => _draft.copyWith(insurers: set),
      };
    });
  }

  Widget _group(_Group g, String title, String hint, List<String> options) {
    final selected = _selected(g);
    // Selected options first, like the demo (C2-Selected).
    final shown = [
      ...options.where(selected.contains),
      ...options.where((o) => !selected.contains(o)),
    ].where((o) => _query.isEmpty || o.contains(_query));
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

  Widget _gender(DoctorGender g, String label) => Expanded(
    child: AppOption(
      label: label,
      selected: _draft.gender == g,
      background: AppColors.page,
      onTap: () => setState(
        () => _draft = _draft.copyWith(
          gender: () => _draft.gender == g ? null : g,
        ),
      ),
    ),
  );

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.controlH),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            AppToggle(value: value, onChanged: onChanged),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final o = widget.options;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                _group(
                  _Group.specialty,
                  context.l10n.commonSpecialties,
                  context.l10n.commonSpecialtyHint,
                  o.specialties,
                ),
                _group(
                  _Group.clinic,
                  context.l10n.commonClinic,
                  context.l10n.commonClinicHint,
                  o.clinics,
                ),
                _group(
                  _Group.service,
                  context.l10n.commonServices,
                  context.l10n.commonServiceHint,
                  o.services,
                ),
                _group(
                  _Group.insurance,
                  context.l10n.commonInsurance2,
                  context.l10n.searchInsuranceHint,
                  o.insurers,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s6),
                  child: Row(
                    spacing: AppSpacing.s8,
                    children: [
                      _gender(DoctorGender.male, context.l10n.searchDoctor),
                      _gender(DoctorGender.female, context.l10n.searchFemale),
                    ],
                  ),
                ),
                _switch(
                  context.l10n.commonEmergency,
                  _draft.emergency,
                  (v) => setState(() => _draft = _draft.copyWith(emergency: v)),
                ),
                _switch(
                  context.l10n.commonDiscounts,
                  _draft.discounts,
                  (v) => setState(() => _draft = _draft.copyWith(discounts: v)),
                ),
              ],
            ),
          ),
        ),
        AppButton(
          context.l10n.homeShowResults(context.digits(widget.countFor(_draft))),
          onPressed: () => Navigator.pop(context, _draft),
        ),
      ],
    );
  }
}
