import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/data/models/appointment.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';
import 'package:urclinic_patient_app/data/repositories/most_searched_repository.dart';
import 'package:urclinic_patient_app/features/appointments/cubit/appointments_cubit.dart';
import 'package:urclinic_patient_app/features/home/cubit/most_searched_cubit.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/cards/clinic_tile.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/home_cubit.dart';
import '../widgets/home_filter_sheet.dart';
import '../widgets/home_widgets.dart';

/// B1-Home (+ B1-Filtered, B2 sort menu, B3 filter sheet).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (c) =>
              HomeCubit(c.read<ClinicRepository>(), c.read<HomeRepository>()),
        ),
        BlocProvider(
          create: (c) => AppointmentsCubit(c.read<AppointmentRepository>()),
        ),
        BlocProvider(
  create: (c) => MostSearchedCubit(c.read<MostSearchedRepository>()),
),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  void _openClinic(BuildContext context, String id) =>
      context.push('${AppRoutes.clinic}?id=$id');

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final text = context.read<AppLocaleCubit>().text;
          final feed = state.feed;
          final mostSearched = context.watch<MostSearchedCubit>().state;
          if (feed == null) return const SizedBox.shrink();
          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () => Future.wait([
                  context.read<HomeCubit>().load(),
                  context.read<AppointmentsCubit>().selectTab(
                    AppointmentsTab.upcoming,
                  ),
                  context.read<MostSearchedCubit>().load(),
                ]),
                edgeOffset: MediaQuery.paddingOf(context).top,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top + AppSpacing.s24,
                    bottom: bottomInset + 84,
                  ),
                  children: [
                    _padded(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.s16,
                        children: [
                          _greeting(
                            context,
                            feed.greeting,
                            feed.firstName,
                            feed.hasUnreadNotifications,
                          ),
                          AppSearchBox(
                            placeholder: text('home.searchHint'),
                            onTap: () => context.push(AppRoutes.search),
                          ),
                          if (context
                                  .watch<AppointmentsCubit>()
                                  .state
                                  .items
                                  .firstOrNull
                              case final next?)
                            NextAppointmentCard(
                              appointment: next,
                              onTap: () => context.go(AppRoutes.appointments),
                            ),
                        ],
                      ),
                    ),
                    _Banners(
                      banners: feed.banners,
                      onTap: (b) => _openClinic(context, b.clinicId),
                    ),
                    const SizedBox(height: AppSpacing.s10),

                    if (feed.offers.isNotEmpty) ...[
                      _padded(
                        AppSectionHeader(
                          text('home.offers'),
                          action: text('home.seeAll'),
                          onAction: () => context.push(AppRoutes.offers),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s10),

                      _hScroll(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s6,
                        ),
                        children: [
                          for (final o in feed.offers)
                            OfferCoupon(
                              offer: o,
                              onTap: () => _openClinic(context, o.clinicId),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s10),
                                      if (mostSearched.isNotEmpty) ...[
                    _padded(
                      Text(text('home.mostSearched'), style: AppText.h2),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    _hScroll(
                      stretch: false,
                      children: [
                        for (final c in mostSearched)
                          MostSearchedItem(
                            clinic: c,
                            onTap: () => _openClinic(context, c.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s24),
                  ],
                    const SizedBox(height: AppSpacing.s24),
                    _padded(_clinicsHeader(context, state)),
                    const SizedBox(height: AppSpacing.s10),
                    _padded(
                      AppList(
                        children: [
                          for (final c in state.clinics)
                            ClinicTile(
                              clinic: c,
                              onTap: () => _openClinic(context, c.id),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                end: AppSpacing.s16,
                bottom: bottomInset + AppSpacing.s8,
                child: const AskButton(),
              ),
              // Keeps scrolled content from running under the status bar.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.paddingOf(context).top,
                child: const ColoredBox(color: AppColors.page),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _padded(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
    child: child,
  );

  /// Horizontal strip (`.up-scroll`), starting at the page padding.
  /// Height follows the content; [stretch] gives items equal height.
  Widget _hScroll({
    required List<Widget> children,
    EdgeInsets padding = EdgeInsets.zero,
    bool stretch = true,
  }) {
    final row = Row(
      crossAxisAlignment: stretch
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: children,
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: padding.copyWith(left: AppSpacing.s16, right: AppSpacing.s16),
      child: stretch ? IntrinsicHeight(child: row) : row,
    );
  }

  Widget _greeting(
    BuildContext context,
    String greeting,
    String name,
    bool unread,
  ) {
    final text = context.read<AppLocaleCubit>().text;
    return Row(
      spacing: AppSpacing.s10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppText.body.copyWith(color: AppColors.muted),
              ),
              Text(
                text('home.hello').replaceAll('{name}', name),
                style: AppText.title.copyWith(fontSize: 28, height: 1.25),
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: AppIcons.map,
          semanticLabel: text('home.map'),
          size: 46,
          background: AppColors.card,
          color: AppColors.navy,
          onTap: () => context.push(AppRoutes.map),
        ),
        AppIconButton(
          icon: AppIcons.bellHome,
          semanticLabel: unread
              ? text('home.notificationsNew')
              : text('home.notifications'),
          size: 46,
          background: AppColors.card,
          color: AppColors.navy,
          showDot: unread,
          onTap: () => context.push(AppRoutes.notifications),
        ),
      ],
    );
  }

  Widget _clinicsHeader(BuildContext context, HomeState state) {
    final cubit = context.read<HomeCubit>();
    final text = context.read<AppLocaleCubit>().text;
    final active = state.filter.activeCount;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(child: Text(text('home.clinics'), style: AppText.h2)),
        AppChip(
          '${text('home.filter')}${active > 0 ? ' ($active)' : ''}',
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
            text('home.sortBy'),
            trailing: AppIcons.chevronDown,
            onTap: () async {
              final s = await showAppMenu<HomeSort>(
                anchor,
                selected: state.sort,
                items: [
                  (HomeSort.az, text('home.sortAz')),
                  (HomeSort.za, text('home.sortZa')),
                  (HomeSort.nearest, text('home.sortNearest')),
                  (HomeSort.discounts, text('home.sortDiscounts')),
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

/// Ad banners strip with page dots.
class _Banners extends StatefulWidget {
  const _Banners({required this.banners, required this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onTap;

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  final _controller = ScrollController();
  int _index = 0;

  static const _step = 315 + AppSpacing.s12;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final i = (_controller.offset / _step).round().clamp(
        0,
        widget.banners.length - 1,
      );
      if (i != _index) setState(() => _index = i);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    return Column(
      spacing: AppSpacing.s10,
      children: [
        SizedBox(
          height: AppSizes.bannerH,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            itemCount: widget.banners.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s12),
            itemBuilder: (_, i) => HomeBannerCard(
              banner: widget.banners[i],
              onTap: () => widget.onTap(widget.banners[i]),
            ),
          ),
        ),
        PageDots(count: widget.banners.length, index: _index),
      ],
    );
  }
}
