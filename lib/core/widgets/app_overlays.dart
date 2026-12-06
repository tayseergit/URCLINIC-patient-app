import 'package:flutter/material.dart';

import '../strings/app_strings.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Opens a bottom sheet styled as `.up-sheet` with a title and close (x),
/// or a custom [trailing] (e.g. "مسح") instead of the close button.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool showClose = true,
  WidgetBuilder? trailing,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          0,
          AppSpacing.s16,
          AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s14,
          children: [
            Row(
              spacing: AppSpacing.s10,
              children: [
                Expanded(child: Text(title, style: AppText.h2)),
                if (trailing != null)
                  trailing(ctx)
                else if (showClose)
                  AppCloseButton(onTap: () => Navigator.pop(ctx)),
              ],
            ),
            Flexible(child: builder(ctx)),
          ],
        ),
      ),
    ),
  );
}

/// Small round close button (`.up-x`): 36px.
class AppCloseButton extends StatelessWidget {
  const AppCloseButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: WidgetStrings.close,
      child: Material(
        color: AppColors.page,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap ?? () {},
          child: const SizedBox.square(
            dimension: 36,
            child: Center(
              child: AppIcon(
                AppIcons.close,
                size: 16,
                strokeWidth: 2.2,
                color: AppColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered dialog styled as `.up-dlg` (320px).
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s24,
            AppSpacing.s16,
            AppSpacing.s16,
          ),
          child: builder(ctx),
        ),
      ),
    ),
  );
}

/// Short dark message (`.up-toast`), e.g. "تم إلغاء الموعد".
void showAppToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          0,
          AppSpacing.s16,
          AppSizes.tabBarH + AppSpacing.s24,
        ),
      ),
    );
}
