import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../core/l10n/l10n.dart';
import '../../profile/cubit/profile_cubits.dart';

/// I3-DeleteConfirm (from I1 "حذف الحساب" and I5 "طلب حذف البيانات").
/// Confirm → I4 pending deletion.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  final repo = context.read<ProfileRepository>();
  final ok = await showAppDialog<bool>(
    context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Text(
          context.l10n.settingsDeleteAccount,
          textAlign: TextAlign.center,
          style: AppText.h2,
        ),
        Text(
          context.l10n.settingsDeleteBody,
          textAlign: TextAlign.center,
          style: AppText.bodySoft,
        ),
        AppButton(
          context.l10n.settingsConfirmDelete,
          variant: AppButtonVariant.red,
          onPressed: () => Navigator.pop(ctx, true),
        ),
        AppButton(
          context.l10n.commonBack,
          variant: AppButtonVariant.ghost,
          onPressed: () => Navigator.pop(ctx, false),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await repo.requestDeletion();
  if (context.mounted) context.go(AppRoutes.pendingDeletion);
}

/// I1-Settings / I1-NotifOff.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.notificationsOn = true});

  final bool notificationsOn;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Shown while the profile is not loaded (the demo's I1-NotifOff link).
  late bool _fallbackNotifications = widget.notificationsOn;

  Future<void> _setNotifications(BuildContext context, bool on) async {
    final cubit = context.read<ProfileCubit>();
    if (cubit.state.profile == null) {
      setState(() => _fallbackNotifications = on);
      return;
    }
    final ok = await cubit.setNotifications(on);
    if (!ok && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  /// Saves on the server first; the app switches when the profile updates.
  Future<void> _setLanguage(BuildContext context, String code) async {
    if (Localizations.localeOf(context).languageCode == code) return;
    final ok = await context.read<ProfileCubit>().setLocale(code);
    if (!ok && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications =
        context.select((ProfileCubit c) => c.state.profile?.notificationsOn) ??
        _fallbackNotifications;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            AppHeader(title: context.l10n.commonSettings),
            const SizedBox(height: AppSpacing.s24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                context.l10n.settingsLanguage,
                style: AppText.h2.copyWith(
                  fontSize: 15,
                  color: AppColors.inkSoft,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            BlocBuilder<AppLocaleCubit, Locale>(
              builder: (context, locale) => AppList(
                children: [
                  AppListItem(
                    title: context.l10n.settingsArabic,
                    leading: const KuwaitFlag(),
                    trailing: AppRadio(selected: locale.languageCode == 'ar'),
                    showChevron: false,
                    onTap: () => _setLanguage(context, 'ar'),
                  ),
                  AppListItem(
                    title: context.l10n.settingsEnglish,
                    leading: const UkFlag(),
                    trailing: AppRadio(selected: locale.languageCode == 'en'),
                    showChevron: false,
                    onTap: () => _setLanguage(context, 'en'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
            AppList(
              children: [
                AppListItem(
                  title: context.l10n.commonNotifications,
                  icon: AppIcons.bell,
                  showChevron: false,
                  trailing: AppToggle(
                    value: notifications,
                    onChanged: (v) => _setNotifications(context, v),
                  ),
                  onTap: () => _setNotifications(context, !notifications),
                ),
                AppListItem(
                  title: context.l10n.settingsChangePassword,
                  icon: AppIcons.lock,
                  onTap: () => context.push(AppRoutes.changePassword),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
            AppList(
              children: [
                AppListItem(
                  title: context.l10n.settingsDeleteAccount,
                  icon: AppIcons.trash,
                  danger: true,
                  onTap: () => showDeleteAccountDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// I2 change password. No validation; the button returns to I1.
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            AppHeader(title: context.l10n.settingsChangePassword),
            const SizedBox(height: AppSpacing.s24),
            AppField(
              label: context.l10n.settingsNewPassword,
              required: true,
              child: AppPasswordField(hint: context.l10n.settingsNewPassword),
            ),
            const SizedBox(height: AppSpacing.s24),
            AppButton(
              context.l10n.settingsChangePassword,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// I4 "حسابك بينحذف بعد X يوم" (full screen, no tabs).
class PendingDeletionScreen extends StatelessWidget {
  const PendingDeletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ProfileRepository>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: AppSpacing.s14,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: const BoxDecoration(
                            color: AppColors.redSoft,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const AppIcon(
                            AppIcons.trash,
                            size: 46,
                            strokeWidth: 1.6,
                            color: AppColors.red,
                          ),
                        ),
                        FutureBuilder<int>(
                          future: repo.deletionDaysLeft(),
                          builder: (context, snap) => Text(
                            snap.hasData
                                ? context.l10n.settingsDeletingIn(
                                    context.digits(snap.data!),
                                  )
                                : '',
                            textAlign: TextAlign.center,
                            style: AppText.title.copyWith(
                              fontSize: 22,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Text(
                            context.l10n.settingsDeletingBody,
                            textAlign: TextAlign.center,
                            style: AppText.body.copyWith(
                              fontSize: 15,
                              height: 1.8,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s10,
                children: [
                  AppButton(
                    context.l10n.settingsRestore,
                    onPressed: () async {
                      await repo.restoreAccount();
                      if (context.mounted) context.go(AppRoutes.home);
                    },
                  ),
                  AppButton(
                    context.l10n.settingsLogout,
                    variant: AppButtonVariant.ghost,
                    onPressed: () => context.go(AppRoutes.login),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// I5 "حول التطبيق".
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void page(String title) => context.push(
      '${AppRoutes.content}?title=${Uri.encodeComponent(title)}',
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            AppHeader(title: context.l10n.commonAbout),
            const SizedBox(height: AppSpacing.s24),
            AppList(
              children: [
                for (final t in [
                  context.l10n.commonPrivacy,
                  context.l10n.commonTerms,
                  context.l10n.settingsHelp,
                  context.l10n.settingsCancellation,
                ])
                  AppListItem(title: t, onTap: () => page(t)),
                AppListItem(
                  title: context.l10n.settingsDataDeletion,
                  onTap: () => showDeleteAccountDialog(context),
                ),
                AppListItem(
                  title: context.l10n.settingsAboutUs,
                  onTap: () => page(context.l10n.settingsAboutUs),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// I6 content page with the demo's placeholder text.
class ContentScreen extends StatelessWidget {
  const ContentScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<(String, List<String>)>>(
          future: context.read<ProfileRepository>().contentPage(title),
          builder: (context, snap) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s24,
            ),
            children: [
              AppHeader(title: title),
              const SizedBox(height: AppSpacing.s16),
              if (snap.data case final sections?)
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s14,
                    children: [
                      for (final (heading, paragraphs) in sections) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.s6),
                          child: Text(heading, style: AppText.h2),
                        ),
                        for (final p in paragraphs)
                          Text(
                            p,
                            style: AppText.body.copyWith(
                              fontSize: 14,
                              height: 1.9,
                              color: AppColors.inkSoft,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
