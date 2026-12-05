import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../core/widgets/measured_page_view.dart';
import '../../../data/models/clinic.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../dev/demo_catalog.g.dart';
import '../../../dev/demo_nav.dart';
import '../../home/widgets/home_widgets.dart';
import '../cubit/clinic_cubit.dart';
import '../widgets/clinic_sheets.dart';
import '../widgets/clinic_widgets.dart';

/// D1-Clinic (+ D2 hours, D3 address, D4 insurance sheets).
class ClinicScreen extends StatelessWidget {
  const ClinicScreen({super.key, required this.clinicId});

  final String clinicId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ClinicCubit(c.read<ClinicRepository>(), clinicId),
      child: const _ClinicView(),
    );
  }
}

class _ClinicView extends StatelessWidget {
  const _ClinicView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ClinicCubit, ClinicState>(
          builder: (context, state) {
            final clinic = state.clinic;
            if (clinic == null) return const SizedBox.shrink();
            void clinicOffers() => context.push(
                  '${AppRoutes.clinicOffers}?id=${clinic.id}'
                  '&name=${Uri.encodeComponent(clinic.name)}',
                );
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s24,
              ),
              children: [
                _header(context, clinic),
                const SizedBox(height: AppSpacing.s24),
                if (clinic.hasEmergency) ...[
                  EmergencyCard(
                    // F1 (emergency booking) is built in module F; until
                    // then the demo placeholder sheet opens.
                    onBook: () => DemoNav.open(
                      'D1-Clinic',
                      const DemoLink(ClinicStrings.bookNow, 'F1-Me'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                ],
                if (state.offers.isNotEmpty) ...[
                  AppSectionHeader(
                    ClinicStrings.offers,
                    action: ClinicStrings.seeAllCount(state.offersTotal),
                    onAction: clinicOffers,
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  _OffersPager(state: state, onTap: clinicOffers),
                  const SizedBox(height: AppSpacing.s24),
                ],
                Text(ClinicStrings.departments, style: AppText.h2),
                const SizedBox(height: AppSpacing.s10),
                for (final d in clinic.departments) ...[
                  DepartmentCard(
                    department: d,
                    onChoose: () => context.push(
                      '${AppRoutes.doctors}?dept=${Uri.encodeComponent(d.name)}',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context, Clinic clinic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The logo (64px + 4px page ring) overlaps the gallery bottom by
        // 28px (`.up-clogo` margin-top: -44px after a 16px gap).
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClinicGallery(
              count: clinic.photoCount,
              onBack: () => context.pop(),
            ),
            const PositionedDirectional(
              start: AppSpacing.s16 - 4,
              bottom: -40,
              child: ClinicLogo(),
            ),
          ],
        ),
        const SizedBox(height: 36 + AppSpacing.s12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s2,
          children: [
            Text(clinic.name, style: AppText.title),
            if (clinic.branch != null)
              Text(
                clinic.branch!,
                style: AppText.body.copyWith(
                  fontSize: 15,
                  color: AppColors.muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        Row(
          spacing: AppSpacing.s8,
          children: [
            const Expanded(
              child: ClinicAction(
                icon: AppIcons.phoneFill,
                label: ClinicStrings.call,
              ),
            ),
            Expanded(
              child: ClinicAction(
                icon: AppIcons.pinFill,
                label: ClinicStrings.address,
                onTap: () => showAddressSheet(context, clinic),
              ),
            ),
            Expanded(
              child: ClinicAction(
                icon: AppIcons.clockFill,
                label: ClinicStrings.hours,
                onTap: () => showHoursSheet(context, clinic),
              ),
            ),
            Expanded(
              child: ClinicAction(
                icon: AppIcons.shield,
                label: ClinicStrings.insurance,
                onTap: () => showInsuranceSheet(context, clinic),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Full-width offer coupons, one per page, with dots.
class _OffersPager extends StatefulWidget {
  const _OffersPager({required this.state, required this.onTap});

  final ClinicState state;
  final VoidCallback onTap;

  @override
  State<_OffersPager> createState() => _OffersPagerState();
}

class _OffersPagerState extends State<_OffersPager> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final offers = widget.state.offers;
    return Column(
      spacing: AppSpacing.s10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
          child: MeasuredPageView(
            onPageChanged: (i) => setState(() => _index = i),
            children: [
              for (final o in offers)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: OfferCoupon(
                    offer: o,
                    width: null,
                    dateStyle: OfferDateStyle.range,
                    onTap: widget.onTap,
                  ),
                ),
            ],
          ),
        ),
        PageDots(count: offers.length, index: _index),
      ],
    );
  }
}
