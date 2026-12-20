import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../core/widgets/measured_page_view.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/insurance_company.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../emergency/widgets/emergency_sheet.dart';
import '../../home/widgets/home_widgets.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/utils/external_launcher.dart';
import '../cubit/clinic_cubit.dart';
import '../widgets/clinic_skeleton.dart';
import '../widgets/clinic_sheets.dart';
import '../widgets/clinic_widgets.dart';
import '../../../core/l10n/l10n.dart';

/// D1-Clinic (+ D2 hours, D3 address, D4 insurance sheets).
class ClinicScreen extends StatelessWidget {
  const ClinicScreen({super.key, required this.clinicId});

  final String clinicId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ClinicCubit(c.read<ClinicRepository>(), clinicId),
      // The server sends both languages: switch the shown texts without a
      // new request when the app language changes.
      child: Builder(
        builder: (context) => BlocListener<AppLocaleCubit, Locale>(
          listenWhen: (a, b) => a.languageCode != b.languageCode,
          listener: (context, locale) =>
              context.read<ClinicCubit>().relocalize(locale.languageCode),
          child: const _ClinicView(),
        ),
      ),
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
            if (state.status == ClinicStatus.loading) {
              return const ClinicSkeleton();
            }
            final clinic = state.clinic;
            if (clinic == null) {
              return _ClinicFailure(offline: state.offline);
            }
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
                _header(context, clinic, state.insurers),
                const SizedBox(height: AppSpacing.s24),
                if (clinic.emergency) ...[
                  EmergencyCard(
                    onBook: () => showEmergencySheet(context, clinic),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                ],
                if (state.offers.isNotEmpty) ...[
                  AppSectionHeader(
                    context.l10n.commonOffers,
                    action: context.l10n.clinicSeeAllCount(
                      context.digits(state.offersTotal),
                    ),
                    onAction: clinicOffers,
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  _OffersPager(state: state, onTap: clinicOffers),
                  const SizedBox(height: AppSpacing.s24),
                ],
                Text(context.l10n.clinicDepartments, style: AppText.h2),
                const SizedBox(height: AppSpacing.s10),
                for (final d in clinic.departments) ...[
                  DepartmentCard(
                    department: d,
                    onChoose: () => context.push(
                      '${AppRoutes.doctors}?clinic=${clinic.id}&deptId=${d.id}'
                      '&dept=${Uri.encodeComponent(d.name)}',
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

  Widget _header(
    BuildContext context,
    Clinic clinic,
    List<InsuranceCompany> insurers,
  ) {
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
              urls: clinic.photoUrls,
              onBack: () => context.pop(),
            ),
            PositionedDirectional(
              start: AppSpacing.s16 - 4,
              bottom: -40,
              child: ClinicLogo(url: clinic.logoUrl),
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
            Expanded(
              child: ClinicAction(
                icon: AppIcons.phoneFill,
                label: context.l10n.clinicCall,
                onTap: clinic.phone == null
                    ? null
                    : () => ExternalLauncher.call(clinic.phone!),
              ),
            ),
            Expanded(
              child: ClinicAction(
                icon: AppIcons.pinFill,
                label: context.l10n.commonAddress,
                onTap: () => showAddressSheet(context, clinic),
              ),
            ),
            Expanded(
              child: ClinicAction(
                icon: AppIcons.clockFill,
                label: context.l10n.clinicHours,
                onTap: () => showHoursSheet(context, clinic),
              ),
            ),
            // Shown only when the clinic has insurance companies to list.
            if (insurers.isNotEmpty)
              Expanded(
                child: ClinicAction(
                  icon: AppIcons.shield,
                  label: context.l10n.commonInsurance2,
                  onTap: () => showInsuranceSheet(context, insurers),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ClinicFailure extends StatelessWidget {
  const _ClinicFailure({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppIconButton(
            icon: AppIcons.back,
            semanticLabel: context.l10n.commonBack,
            size: 46,
            background: AppColors.card,
            color: AppColors.navy,
            onTap: () => context.pop(),
          ),
        ),
        const SizedBox(height: AppSpacing.s24),
        AppErrorView(
          offline: offline,
          onRetry: () => context.read<ClinicCubit>().load(),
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
