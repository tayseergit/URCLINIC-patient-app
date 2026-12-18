import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/clinic.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../core/l10n/l10n.dart';

class MapState {
  const MapState({this.branches = const [], this.selected});

  final List<Clinic> branches;
  final Clinic? selected;
}

/// C3 map: published branches and the selected pin.
class MapCubit extends Cubit<MapState> {
  MapCubit(ClinicRepository repo, {bool selectFirst = false})
    : super(const MapState()) {
    repo.mapBranches().then((b) {
      if (!isClosed) {
        emit(MapState(branches: b, selected: selectFirst ? b.first : null));
      }
    });
  }

  void select(Clinic c) =>
      emit(MapState(branches: state.branches, selected: c));

  /// "حدد موقعي" (C3-PinSelected → C3-WithLocation).
  void locate() => emit(MapState(branches: state.branches));
}

/// C3-WithLocation / C3-PinSelected. The map is a static image (no Google
/// Maps, no location permission); the user's dot is fixed like the demo.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key, this.selectFirst = false});

  final bool selectFirst;

  /// Demo frame the map art and pin positions are drawn for.
  static const _frame = Size(390, 844);
  static const _me = Offset(176, 452);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          MapCubit(c.read<ClinicRepository>(), selectFirst: selectFirst),
      child: BlocBuilder<MapCubit, MapState>(
        builder: (context, s) {
          final cubit = context.read<MapCubit>();
          final selected = s.selected;
          return Scaffold(
            backgroundColor: AppColors.mapLand,
            body: Stack(
              children: [
                Positioned.fill(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox.fromSize(
                      size: _frame,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: SvgPicture.asset('assets/images/map.svg'),
                          ),
                          for (final b in s.branches)
                            if (b.mapX != null && b.mapY != null)
                              Positioned(
                                left: b.mapX! * _frame.width - 22,
                                top: b.mapY! * _frame.height - 44,
                                child: _Pin(
                                  label: b.label,
                                  selected: b == selected,
                                  onTap: () => cubit.select(b),
                                ),
                              ),
                          Positioned(
                            left: _me.dx - 9,
                            top: _me.dy - 9,
                            child: const _MeDot(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        top: AppSpacing.s16,
                        start: AppSpacing.s16,
                        end: AppSpacing.s16,
                        child: Row(
                          spacing: AppSpacing.s10,
                          children: [
                            _Float(
                              child: AppIconButton(
                                icon: AppIcons.back,
                                semanticLabel: context.l10n.commonBack,
                                onTap: () => context.pop(),
                              ),
                            ),
                            Container(
                              height: 46,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                boxShadow: AppShadows.float,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                context.l10n.commonMap,
                                style: AppText.h2.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PositionedDirectional(
                        end: AppSpacing.s16,
                        bottom: selected == null ? AppSpacing.s24 : 128,
                        child: _Float(
                          child: AppIconButton(
                            icon: AppIcons.locate,
                            semanticLabel: context.l10n.mapLocateMe,
                            onTap: cubit.locate,
                          ),
                        ),
                      ),
                      if (selected != null)
                        PositionedDirectional(
                          start: AppSpacing.s16,
                          end: AppSpacing.s16,
                          bottom: AppSpacing.s24,
                          child: _BranchCard(
                            clinic: selected,
                            onTap: () => context.push(
                              '${AppRoutes.clinic}?id=${selected.id}',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// `.up-ibtn.float`: icon button with the float shadow.
class _Float extends StatelessWidget {
  const _Float({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: AppShadows.float,
    ),
    child: child,
  );
}

/// Map pin (`.up-pin`): rotated drop with a tooth icon.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 42.0 : 34.0;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: OverflowBox(
            maxWidth: 60,
            maxHeight: 60,
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: selected ? AppColors.navy : AppColors.blue,
                  border: Border.all(color: AppColors.card, width: 2),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(size / 2),
                    topRight: Radius.circular(size / 2),
                    bottomRight: Radius.circular(size / 2),
                  ),
                  boxShadow: AppShadows.float,
                ),
                alignment: Alignment.center,
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: const AppIcon(
                    AppIcons.tooth,
                    size: 17,
                    color: AppColors.onColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// User location dot (`.up-me`).
class _MeDot extends StatelessWidget {
  const _MeDot();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.mapYou,
      image: true,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.card, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withValues(alpha: 0.18),
              spreadRadius: 12,
            ),
          ],
        ),
      ),
    );
  }
}

/// Selected branch card (`.up-branch`).
class _BranchCard extends StatelessWidget {
  const _BranchCard({required this.clinic, required this.onTap});

  final Clinic clinic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.xl);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: AppShadows.float),
      child: Material(
        color: AppColors.card,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                const AppThumb(size: 56, radius: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clinic.label,
                        style: AppText.body.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                      Text(clinic.area ?? '', style: AppText.caption),
                    ],
                  ),
                ),
                const AppIcon(
                  AppIcons.chevron,
                  size: 18,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
