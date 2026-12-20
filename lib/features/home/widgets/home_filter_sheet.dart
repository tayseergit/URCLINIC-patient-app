import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_overlays.dart';
import '../cubit/home_cubit.dart';
import '../../../core/l10n/l10n.dart';

/// Opens the B3 filter sheet. Returns the filter to apply, or null.
Future<HomeFilter?> showHomeFilterSheet(
  BuildContext context, {
  required HomeFilter initial,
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
      countFor: countFor,
    ),
  );
}

class _HomeFilterBody extends StatefulWidget {
  const _HomeFilterBody({
    super.key,
    required this.initial,
    required this.countFor,
  });

  final HomeFilter initial;
  final int Function(HomeFilter) countFor;

  @override
  State<_HomeFilterBody> createState() => _HomeFilterBodyState();
}

class _HomeFilterBodyState extends State<_HomeFilterBody> {
  late HomeFilter _draft = widget.initial;

  void clear() => setState(() => _draft = const HomeFilter());

  @override
  Widget build(BuildContext context) {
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
              AppFilterOption(
                title: context.l10n.commonInsurance,
                checked: _draft.insurance,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(insurance: !_draft.insurance),
                ),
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
