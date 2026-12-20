import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/home_feed.dart';

/// C1-BeforeTyping empty card (`.up-empty`).
class SearchIdle extends StatelessWidget {
  const SearchIdle({super.key});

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
class SearchResultRow extends StatelessWidget {
  const SearchResultRow({super.key, required this.result, required this.onTap});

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
                  if (_subtitle(context, r) case final line?)
                    Text(line, style: AppText.caption.copyWith(height: 1.6)),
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

/// Second line of a result: the demo's ready-made text, or (API) the
/// specialty of a service and the clinic the result belongs to.
String? _subtitle(BuildContext context, SearchResult r) {
  if (r.subtitle != null) return r.subtitle;
  final parts = [
    if (r.type == SearchResultType.service && r.departmentName != null)
      context.l10n.searchSpecialtyLine(r.departmentName!),
    if (r.type != SearchResultType.clinic && r.clinicLabel != null)
      r.clinicLabel!,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
