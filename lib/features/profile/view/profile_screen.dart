import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../auth/cubit/auth_session_cubit.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/profile_skeleton.dart';
import '../../../core/l10n/l10n.dart';

/// H1 profile tab. "تواصل معنا" has no action in the demo.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ProfileCubit is app-level: the splash loaded it, so this opens ready.
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final p = state.profile;
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                120,
              ),
              children: [
                AppHeader(
                  title: context.l10n.commonTabProfile,
                  showBack: false,
                ),
                if (state.status == ProfileStatus.loading) ...[
                  const SizedBox(height: AppSpacing.s16),
                  const ProfileSkeleton(),
                ] else if (state.status == ProfileStatus.failure)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s24),
                    child: AppErrorView(
                      offline: state.offline,
                      onRetry: () => context.read<ProfileCubit>().load(),
                    ),
                  )
                else if (p != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  AppCard(
                    child: Row(
                      spacing: AppSpacing.s14,
                      children: [
                        const AppAvatar(),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.firstName} ${p.lastName}',
                                style: AppText.bodyStrong.copyWith(
                                  fontSize: 17,
                                ),
                              ),
                              Text(
                                ltrIsolate(p.email),
                                style: AppText.body.copyWith(
                                  fontSize: 13.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppList(
                    children: [
                      AppListItem(
                        title: context.l10n.profileEditProfile,
                        icon: AppIcons.edit,
                        onTap: () => context.push(AppRoutes.editProfile),
                      ),
                      AppListItem(
                        title: context.l10n.profileMedical,
                        icon: AppIcons.heart,
                        onTap: () => context.push(AppRoutes.medical),
                      ),
                      AppListItem(
                        title: context.l10n.profileOtherPatient,
                        icon: AppIcons.users,
                        onTap: () => context.push(AppRoutes.patients),
                      ),
                      AppListItem(
                        title: context.l10n.commonMyAppointments,
                        subtitle: context.l10n.profileMyAppointmentsHint,
                        icon: AppIcons.calendar,
                        onTap: () => context.go(
                          '${AppRoutes.appointments}?tab=completed',
                        ),
                      ),
                      AppListItem(
                        title: context.l10n.profileNotifications,
                        icon: AppIcons.bell,
                        trailing: p.unreadNotifications > 0
                            ? _CountBadge(p.unreadNotifications)
                            : null,
                        onTap: () => context.push(AppRoutes.notifications),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppList(
                    children: [
                      AppListItem(
                        title: context.l10n.commonSettings,
                        icon: AppIcons.settings,
                        onTap: () => context.push(AppRoutes.settings),
                      ),
                      AppListItem(
                        title: context.l10n.commonAbout,
                        icon: AppIcons.info,
                        onTap: () => context.push(AppRoutes.about),
                      ),
                      AppListItem(
                        title: context.l10n.commonContactUs,
                        icon: AppIcons.support,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppList(
                    children: [
                      AppListItem(
                        title: context.l10n.profileLogout,
                        icon: AppIcons.logout,
                        danger: true,
                        showChevron: false,
                        onTap: () async {
                          await context.read<AuthSessionCubit>().logout();
                          if (context.mounted) context.go(AppRoutes.login);
                        },
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// `.up-cnt-badge`
class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.profileUnread(count, context.digits(count)),
      child: Container(
        constraints: const BoxConstraints(minWidth: 22),
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(11),
        ),
        alignment: Alignment.center,
        child: ExcludeSemantics(
          child: Text(
            context.digits(count),
            style: AppText.caption.copyWith(
              color: AppColors.onColor,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
