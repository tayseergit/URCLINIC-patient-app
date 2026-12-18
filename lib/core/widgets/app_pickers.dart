import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';
import 'app_overlays.dart';
import '../l10n/l10n.dart';

enum PickSource { photos, files, camera }

/// X2 sheet: "ألبوم الصور / الملفات / الكاميرا" (`.up-pick`).
/// Only the source choice: the caller picks the file (see `ReportPicker`).
Future<PickSource?> showPickSourceSheet(
  BuildContext context, {
  required String title,
}) {
  Widget pick(BuildContext ctx, PickSource s, String icon, String label) {
    return InkWell(
      onTap: () => Navigator.pop(ctx, s),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: AppIcon(icon, color: AppColors.blue),
            ),
            Text(label, style: AppText.bodyStrong),
          ],
        ),
      ),
    );
  }

  return showAppSheet<PickSource>(
    context,
    title: title,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pick(ctx, PickSource.photos, AppIcons.image, context.l10n.pickerPhotos),
        pick(ctx, PickSource.files, AppIcons.file, context.l10n.pickerFiles),
        pick(
          ctx,
          PickSource.camera,
          AppIcons.camera,
          context.l10n.pickerCamera,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          context.l10n.pickerFormats,
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(fontSize: 13),
        ),
      ],
    ),
  );
}

/// Attached file row (`.up-file`) with remove (x).
class AppFileChip extends StatelessWidget {
  const AppFileChip({super.key, required this.name, this.onRemove});

  final String name;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.controlH),
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.s14,
        end: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        spacing: AppSpacing.s10,
        children: [
          const AppIcon(AppIcons.file, color: AppColors.blue),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              style: AppText.body,
            ),
          ),
          Semantics(
            label: context.l10n.pickerRemoveFile,
            child: AppCloseButton(onTap: onRemove),
          ),
        ],
      ),
    );
  }
}

/// Fixed bottom action bar (`.up-bar`): page background, top divider.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.page,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s12,
          AppSpacing.s16,
          AppSpacing.s24,
        ),
        child: child,
      ),
    );
  }
}
