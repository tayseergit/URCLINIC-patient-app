import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/cards/clinic_tile.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/home_repository.dart';
import '../cubit/home_cubit.dart';
import '../widgets/home_banners.dart';
import '../widgets/home_clinics_header.dart';
import '../widgets/home_greeting.dart';
import '../widgets/home_layout.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/home_widgets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';

/// B1-Home (+ B1-Filtered, B2 sort menu, B3 filter sheet).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => HomeCubit(
        c.read<ClinicRepository>(),
        c.read<HomeRepository>(),
        c.read<AppointmentRepository>(),
      ),
      // The server sends both languages: switch the shown texts without a
      // new request when the app language changes (the tab stays alive).
      child: BlocListener<AppLocaleCubit, Locale>(
        listenWhen: (a, b) => a.languageCode != b.languageCode,
        listener: (context, locale) =>
            context.read<HomeCubit>().relocalize(locale.languageCode),
        child: const _HomeView(),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return Stack(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (state.status) {
                  HomeStatus.loading => const HomeSkeleton(
                    key: ValueKey('skeleton'),
                  ),
                  HomeStatus.failure => _HomeFailure(
                    key: const ValueKey('failure'),
                    offline: state.offline,
                  ),
                  HomeStatus.ready => _HomeBody(
                    key: const ValueKey('body'),
                    state: state,
                  ),
                },
              ),
              // Keeps scrolled content from running under the status bar.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: top,
                child: const ColoredBox(color: AppColors.page),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeFailure extends StatelessWidget {
  const _HomeFailure({super.key, required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: AppErrorView(
            offline: offline,
            onRetry: () => context.read<HomeCubit>().load(),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({super.key, required this.state});

  final HomeState state;

  void _openClinic(BuildContext context, String id) =>
      context.push('${AppRoutes.clinic}?id=$id');

  @override
  Widget build(BuildContext context) {
    final feed = state.feed!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final next = feed.nextAppointment;
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => context.read<HomeCubit>().load(),
          edgeOffset: MediaQuery.paddingOf(context).top,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + AppSpacing.s24,
              bottom: bottomInset + 84,
            ),
            children: [
              HomePadded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    HomeGreeting(
                      greeting: feed.greeting,
                      name: feed.firstName,
                      unread: feed.hasUnreadNotifications,
                    ),
                    AppSearchBox(
                      placeholder: context.l10n.commonSearchHint,
                      onTap: () => context.push(AppRoutes.search),
                    ),
                    if (next != null)
                      NextAppointmentCard(
                        appointment: next,
                        onTap: () => context.go(AppRoutes.appointments),
                      ),
                  ],
                ),
              ),
              HomeBanners(
                banners: feed.banners,
                onTap: (b) => _openClinic(context, b.clinicId),
              ),
              const SizedBox(height: AppSpacing.s10),
              if (feed.offers.isNotEmpty) ...[
                HomePadded(
                  child: AppSectionHeader(
                    context.l10n.commonOffers,
                    action: context.l10n.homeSeeAll,
                    onAction: () => context.push(AppRoutes.offers),
                  ),
                ),
                const SizedBox(height: AppSpacing.s10),
                HomeHScroll(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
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
              if (feed.mostSearched.isNotEmpty) ...[
                HomePadded(
                  child: Text(context.l10n.homeMostSearched, style: AppText.h2),
                ),
                const SizedBox(height: AppSpacing.s10),
                HomeHScroll(
                  stretch: false,
                  children: [
                    for (final c in feed.mostSearched)
                      MostSearchedItem(
                        clinic: c,
                        onTap: () => _openClinic(context, c.id),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s24),
              ],
              const SizedBox(height: AppSpacing.s24),
              HomePadded(child: HomeClinicsHeader(state: state)),
              const SizedBox(height: AppSpacing.s10),
              HomePadded(
                child: AppList(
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
      ],
    );
  }
}
