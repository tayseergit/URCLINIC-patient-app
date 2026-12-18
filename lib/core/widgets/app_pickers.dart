import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';
import 'app_overlays.dart';
import '../l10n/l10n.dart';

enum PickSource { photos, files, camera }

/// X2 sheet: "ألبوم الصور / الملفات / الكاميرا" (`.up-pick`).
/// Demo only: no real picker; the caller attaches a mock file.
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

/// X3: system-style permission alert (`.up-os`). Returns true on "سماح".
/// Demo only: imitates the OS dialog, no real permission request.
Future<bool> showOsPermissionDialog(
  BuildContext context, {
  String? title,
  String? body,
}) async {
  final titleText = title ?? context.l10n.pickerPermissionTitle;
  final bodyText = body ?? context.l10n.pickerPermissionBody;
  const blue = Color(0xFF007AFF);
  const line = Color(0xFFC8C8CC);
  final allowed = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: AppColors.overlay,
    builder: (ctx) {
      Widget btn(String label, bool value, {bool bold = false}) => Expanded(
        child: InkWell(
          onTap: () => Navigator.pop(ctx, value),
          child: SizedBox(
            height: AppSizes.touchMin,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: blue,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      );
      return Center(
        child: Material(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 270,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Column(
                    spacing: AppSpacing.s2,
                    children: [
                      Text(
                        titleText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        bodyText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: line),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      btn(context.l10n.pickerDeny, false),
                      const VerticalDivider(width: 1, color: line),
                      btn(context.l10n.pickerAllow, true, bold: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return allowed ?? false;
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
