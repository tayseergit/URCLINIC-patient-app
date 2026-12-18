import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/search_cubit.dart';
import '../widgets/search_filter_sheet.dart';
import '../../../core/l10n/l10n.dart';
import '../widgets/search_chip_label.dart';

/// C1 search: before typing / results / chips, with the C2 filter sheet.
class SearchScreen extends StatelessWidget {
  const SearchScreen({
    super.key,
    this.query = '',
    this.filter,
    this.openFilter = false,
  });

  final String query;
  final SearchFilter? filter;

  /// Opens C2 on start (when reached from a placeholder link).
  final bool openFilter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          SearchCubit(c.read<ClinicRepository>(), query: query, filter: filter),
      child: _SearchView(openFilter: openFilter),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView({required this.openFilter});

  final bool openFilter;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  late final _controller = TextEditingController(
    text: context.read<SearchCubit>().state.query,
  );

  @override
  void initState() {
    super.initState();
    if (widget.openFilter) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _filter());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _filter() async {
    final cubit = context.read<SearchCubit>();
    var options = cubit.state.options;
    options ??= await context.read<ClinicRepository>().searchFilterOptions();
    if (!mounted) return;
    final f = await showSearchFilterSheet(
      context,
      initial: cubit.state.filter,
      options: options,
      countFor: cubit.countFor,
    );
    if (f != null) await cubit.applyFilter(f);
  }

  /// Demo: back from results returns to "before typing" (C1-AllTypes →
  /// C1-BeforeTyping); otherwise back to home.
  void _back() {
    final cubit = context.read<SearchCubit>();
    if (cubit.state.query.isNotEmpty) {
      _controller.clear();
      cubit.setQuery('');
    } else {
      context.pop();
    }
  }

  void _open(SearchResult r) {
    switch (r.type) {
      case SearchResultType.doctor:
        context.push('${AppRoutes.doctor}?id=${r.targetId ?? ''}');
      case SearchResultType.clinic:
        context.push('${AppRoutes.clinic}?id=${r.targetId ?? ''}');
      case SearchResultType.specialty:
        context.push(
          '${AppRoutes.doctors}?dept=${Uri.encodeComponent(r.title)}',
        );
      case SearchResultType.service:
        final dept = r.subtitle?.split(': ').last ?? r.title;
        context.push('${AppRoutes.doctors}?dept=${Uri.encodeComponent(dept)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, s) => ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                128,
              ),
              children: [
                Row(
                  spacing: AppSpacing.s12,
                  children: [
                    AppIconButton(
                      icon: AppIcons.back,
                      semanticLabel: context.l10n.commonBack,
                      onTap: _back,
                    ),
                    Expanded(
                      child: AppSearchField(
                        controller: _controller,
                        hint: context.l10n.commonSearchHint,
                        autofocus: s.query.isEmpty && s.filter.isEmpty,
                        onChanged: cubit.setQuery,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    AppChip(
                      filterLabel(context, s.filter.count),
                      leading: AppIcons.filter,
                      onTap: _filter,
                    ),
                    for (final c in cubit.chips)
                      AppChip(
                        searchChipLabel(context, c),
                        on: true,
                        trailing: AppIcons.close,
                        semanticLabel: context.l10n.commonRemove(
                          searchChipLabel(context, c),
                        ),
                        onTap: () => cubit.removeChip(c),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                if (s.isIdle)
                  const _Idle()
                else if (s.results.isNotEmpty)
                  AppList(
                    children: [
                      for (final r in s.results)
                        _ResultRow(result: r, onTap: () => _open(r)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// C1-BeforeTyping empty card (`.up-empty`).
class _Idle extends StatelessWidget {
  const _Idle();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s16 * 2,
      ),
      child: Column(
        spacing: AppSpacing.s10,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.blueSoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon(
              AppIcons.search,
              size: 30,
              color: AppColors.blue,
            ),
          ),
          Text(
            context.l10n.searchEmptyTitle,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          Text(
            context.l10n.searchEmptyHint,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(
              fontSize: 13.5,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Result row (`.up-res`).
class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result, required this.onTap});

  final SearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final (tag, icon, round, iconBg) = switch (r.type) {
      SearchResultType.doctor => (
        context.l10n.searchDoctor,
        AppIcons.user,
        true,
        false,
      ),
      SearchResultType.clinic => (
        context.l10n.searchClinic,
        AppIcons.tooth,
        false,
        false,
      ),
      SearchResultType.specialty => (
        context.l10n.searchSpecialty,
        AppIcons.stethoscope,
        false,
        true,
      ),
      SearchResultType.service => (
        context.l10n.searchService,
        AppIcons.stethoscope,
        false,
        true,
      ),
    };
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: iconBg ? AppColors.page : AppColors.blueSoft,
                borderRadius: BorderRadius.circular(round ? 26 : 16),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                icon,
                size: 24,
                strokeWidth: 1.6,
                color: iconBg ? AppColors.blue : AppColors.placeholder,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  AppTag(tag),
                  Text(
                    r.title,
                    style: AppText.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                  if (r.subtitle != null)
                    Text(
                      r.subtitle!,
                      style: AppText.caption.copyWith(height: 1.6),
                    ),
                ],
              ),
            ),
            const AppIcon(AppIcons.chevron, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
