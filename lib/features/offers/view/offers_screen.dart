import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/offers_cubit.dart';
import '../widgets/offers_filter_sheet.dart';
import '../widgets/offers_skeleton.dart';
import '../../../core/l10n/l10n.dart';
import '../widgets/offers_sort_label.dart';

/// B4-Offers, or B4-Offers-FromClinic when [clinicId] / [clinicName] set
/// (+ B4-Offers-Filtered, B5 filter sheet, B6 sort menu).
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key, this.clinicId, this.clinicName});

  final String? clinicId;
  final String? clinicName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => OffersCubit(
        c.read<ClinicRepository>(),
        clinicId: clinicId,
        clinicName: clinicName,
      ),
      child: const _OffersView(),
    );
  }
}

class _OffersView extends StatelessWidget {
  const _OffersView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OffersCubit, OffersState>(
          builder: (context, state) {
            final offers = state.offers;
            if (state.status != OffersStatus.ready) {
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.s16),
                children: [
                  AppHeader(title: context.l10n.offersTitle),
                  const SizedBox(height: AppSpacing.s16),
                  if (state.status == OffersStatus.loading)
                    const OffersSkeleton()
                  else
                    AppErrorView(offline: state.offline, onRetry: cubit.load),
                ],
              );
            }
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.s16),
              children: [
                AppHeader(title: context.l10n.offersTitle),
                const SizedBox(height: AppSpacing.s16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppChip(
                      filterLabel(context, state.filter.count),
                      leading: AppIcons.filter,
                      onTap: () async {
                        final f = await showOffersFilterSheet(
                          context,
                          state: state,
                          countFor: cubit.countFor,
                        );
                        if (f != null) cubit.applyFilter(f);
                      },
                    ),
                    Builder(
                      builder: (anchor) => AppChip(
                        context.l10n.offersSortLabel(state.sort.label(context)),
                        trailing: AppIcons.chevronDown,
                        onTap: () async {
                          final s = await showAppMenu<OffersSort>(
                            anchor,
                            selected: state.sort,
                            items: [
                              for (final s in OffersSort.values)
                                (s, s.label(context)),
                            ],
                          );
                          if (s != null) cubit.setSort(s);
                        },
                      ),
                    ),
                  ],
                ),
                if (!state.filter.isEmpty) ...[
                  const SizedBox(height: AppSpacing.s16),
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: [
                      for (final v in state.filter.values)
                        AppChip(
                          v,
                          on: true,
                          trailing: AppIcons.close,
                          semanticLabel: context.l10n.commonRemove(v),
                          onTap: () => cubit.removeValue(v),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                for (final o in offers) ...[
                  OfferCoupon(
                    offer: o,
                    width: null,
                    dateStyle: OfferDateStyle.clinicAndUntil,
                    onTap: () =>
                        context.push('${AppRoutes.clinic}?id=${o.clinicId}'),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
