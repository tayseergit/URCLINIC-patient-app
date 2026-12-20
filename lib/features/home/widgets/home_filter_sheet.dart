import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/models/insurance_company.dart';
import '../cubit/home_cubit.dart';
import '../../../core/l10n/l10n.dart';

/// Opens the B3 filter sheet. Returns the filter to apply, or null.
Future<HomeFilter?> showHomeFilterSheet(
  BuildContext context, {
  required HomeFilter initial,
  required List<InsuranceCompany> insuranceCompanies,
  required int Function(HomeFilter) countFor,
}) {
  final key = GlobalKey<_HomeFilterBodyState>();
  return showAppSheet<HomeFilter>(
    context,
    title: context.l10n.commonFilter,
    trailing: (_) => AppLink(
      context.l10n.homeClear,
      fontSize: 15,
      onTap: () => key.currentState?.clear(),
    ),
    builder: (_) => _HomeFilterBody(
      key: key,
      initial: initial,
      companies: insuranceCompanies,
      countFor: countFor,
    ),
  );
}

class _HomeFilterBody extends StatefulWidget {
  const _HomeFilterBody({
    super.key,
    required this.initial,
    required this.companies,
    required this.countFor,
  });

  final HomeFilter initial;
  final List<InsuranceCompany> companies;
  final int Function(HomeFilter) countFor;

  @override
  State<_HomeFilterBody> createState() => _HomeFilterBodyState();
}

class _HomeFilterBodyState extends State<_HomeFilterBody> {
  late HomeFilter _draft = widget.initial;

  bool _insuranceOpen = false;

  void clear() => setState(() => _draft = const HomeFilter());

  void _toggleInsurer(int id, bool on) {
    final set = {..._draft.insurerIds};
    on ? set.add(id) : set.remove(id);
    setState(() => _draft = _draft.copyWith(insurerIds: set));
  }

  @override
  Widget build(BuildContext context) {
    final allOn = _draft.insurerIds.length == widget.companies.length;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              AppFilterOption(
                title: context.l10n.commonEmergency,
                subtitle: context.l10n.homeEmergencyHint,
                checked: _draft.emergency,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(emergency: !_draft.emergency),
                ),
              ),
              AppFilterOption(
                title: context.l10n.commonDiscounts,
                checked: _draft.discounts,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(discounts: !_draft.discounts),
                ),
              ),
              // Hidden when the companies could not be loaded.
              if (widget.companies.isNotEmpty) ...[
                AppFilterOption(
                  title: context.l10n.commonInsurance,
                  subtitle: context.l10n.homeInsuranceHint,
                  checked: _draft.insurerIds.isNotEmpty,
                  expanded: _insuranceOpen,
                  onTap: () => setState(() => _insuranceOpen = !_insuranceOpen),
                ),
                if (_insuranceOpen)
                  Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s6,
                      AppSpacing.s16,
                      AppSpacing.s12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.page,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      children: [
                        AppCheckRow(
                          label: context.l10n.homeAll,
                          boxFirst: false,
                          checked: allOn,
                          onChanged: (on) => setState(
                            () => _draft = _draft.copyWith(
                              insurerIds: on
                                  ? {for (final c in widget.companies) c.id}
                                  : {},
                            ),
                          ),
                        ),
                        for (final c in widget.companies)
                          AppCheckRow(
                            label: c.name,
                            boxFirst: false,
                            checked: _draft.insurerIds.contains(c.id),
                            onChanged: (on) => _toggleInsurer(c.id, on),
                          ),
                      ],
                    ),
                  ),
              ],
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
