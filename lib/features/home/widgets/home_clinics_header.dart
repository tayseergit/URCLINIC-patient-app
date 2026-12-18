import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_icon.dart';
import '../cubit/home_cubit.dart';
import 'home_filter_sheet.dart';
import '../../../core/l10n/l10n.dart';

/// "العيادات" title with the filter and sort chips.
class HomeClinicsHeader extends StatelessWidget {
  const HomeClinicsHeader({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final active = state.filter.activeCount;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(child: Text(context.l10n.homeClinics, style: AppText.h2)),
        AppChip(
          '${context.l10n.commonFilter}${active > 0 ? ' ($active)' : ''}',
          leading: AppIcons.filter,
          alert: active > 0,
          onTap: () async {
            final f = await showHomeFilterSheet(
              context,
              initial: state.filter,
              insuranceCompanies: state.insuranceCompanies,
              countFor: cubit.countFor,
            );
            if (f != null) cubit.applyFilter(f);
          },
        ),
        Builder(
          builder: (anchor) => AppChip(
            context.l10n.homeSortBy,
            trailing: AppIcons.chevronDown,
            onTap: () async {
              final s = await showAppMenu<HomeSort>(
                anchor,
                selected: state.sort,
                items: [
                  (HomeSort.az, context.l10n.homeSortAz),
                  (HomeSort.za, context.l10n.homeSortZa),
                  (HomeSort.nearest, context.l10n.homeSortNearest),
                  (HomeSort.discounts, context.l10n.commonDiscounts),
                ],
              );
              if (s != null) cubit.setSort(s);
            },
          ),
        ),
      ],
    );
  }
}
