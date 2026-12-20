import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/search_cubit.dart';
import '../widgets/search_filter_sheet.dart';
import '../widgets/search_result_widgets.dart';
import '../widgets/search_skeleton.dart';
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

  /// A doctor, clinic, specialty or service opens its page. Results of the
  /// API carry their `clinicId`; the mock ones keep the demo's targets.
  void _open(SearchResult r) {
    final clinic = r.clinicId == null ? '' : 'clinic=${r.clinicId}&';
    final deptId = r.departmentId == null ? '' : '&deptId=${r.departmentId}';
    switch (r.type) {
      case SearchResultType.doctor:
        context.push(
          '${AppRoutes.doctor}?${clinic}id=${r.targetId ?? ''}$deptId',
        );
      case SearchResultType.clinic:
        context.push('${AppRoutes.clinic}?id=${r.targetId ?? ''}');
      case SearchResultType.specialty:
        context.push(
          '${AppRoutes.doctors}?${clinic}dept='
          '${Uri.encodeComponent(r.title)}$deptId',
        );
      case SearchResultType.service:
        final dept =
            r.departmentName ?? r.subtitle?.split(': ').last ?? r.title;
        context.push(
          '${AppRoutes.doctors}?${clinic}dept='
          '${Uri.encodeComponent(dept)}$deptId',
        );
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
                if (s.status == SearchStatus.loading)
                  const SearchSkeleton()
                else if (s.status == SearchStatus.failure)
                  AppErrorView(offline: s.offline, onRetry: cubit.load)
                else if (s.isIdle)
                  const SearchIdle()
                else if (s.results.isNotEmpty)
                  AppList(
                    children: [
                      for (final r in s.results)
                        SearchResultRow(result: r, onTap: () => _open(r)),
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
