import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_overlays.dart';
import '../cubit/home_cubit.dart';

/// Opens the B3 filter sheet. Returns the filter to apply, or null.
Future<HomeFilter?> showHomeFilterSheet(
  BuildContext context, {
  required HomeFilter initial,
  required List<String> insuranceCompanies,
  required int Function(HomeFilter) countFor,
}) {
  final key = GlobalKey<_HomeFilterBodyState>();
  final text = context.read<AppLocaleCubit>().text;
  return showAppSheet<HomeFilter>(
    context,
    title: text('home.filter'),
    trailing: (_) => AppLink(
      text('home.clear'),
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
  final List<String> companies;
  final int Function(HomeFilter) countFor;

  @override
  State<_HomeFilterBody> createState() => _HomeFilterBodyState();
}

class _HomeFilterBodyState extends State<_HomeFilterBody> {
  late HomeFilter _draft = widget.initial;
  bool _insuranceOpen = false;

  void clear() => setState(() => _draft = const HomeFilter());

  void _toggleInsurer(String name, bool on) {
    final set = {..._draft.insurers};
    on ? set.add(name) : set.remove(name);
    setState(() => _draft = _draft.copyWith(insurers: set));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.read<AppLocaleCubit>().text;
    final allOn = _draft.insurers.length == widget.companies.length;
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
                title: text('home.emergency'),
                subtitle: text('home.emergencyHint'),
                checked: _draft.emergency,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(emergency: !_draft.emergency),
                ),
              ),
              AppFilterOption(
                title: text('home.discounts'),
                checked: _draft.discounts,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(discounts: !_draft.discounts),
                ),
              ),
              AppFilterOption(
                title: text('home.insurance'),
                subtitle: text('home.insuranceHint'),
                checked: _draft.insurers.isNotEmpty,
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
                        label: text('home.all'),
                        boxFirst: false,
                        checked: allOn,
                        onChanged: (on) => setState(
                          () => _draft = _draft.copyWith(
                            insurers: on ? {...widget.companies} : {},
                          ),
                        ),
                      ),
                      for (final c in widget.companies)
                        AppCheckRow(
                          label: c,
                          boxFirst: false,
                          checked: _draft.insurers.contains(c),
                          onChanged: (on) => _toggleInsurer(c, on),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          AppButton(
            text('home.showResults').replaceAll(
              '{count}',
              widget.countFor(_draft).toString(),
            ),
            onPressed: () => Navigator.pop(context, _draft),
          ),
        ],
      ),
    );
  }
}
