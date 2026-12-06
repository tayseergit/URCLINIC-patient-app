import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Status / info tag (`.up-tag`).
enum AppTagTone { neutral, emergency, insurance, info, ok, warn, dependant, ad }

class AppTag extends StatelessWidget {
  const AppTag(
    this.label, {
    super.key,
    this.tone = AppTagTone.neutral,
    this.large = false,
    this.icon,
    this.iconFilled = false,
  });

  final String label;
  final AppTagTone tone;

  /// `.up-tag.lg`
  final bool large;
  final String? icon;
  final bool iconFilled;

  (Color, Color) get _colors => switch (tone) {
    AppTagTone.neutral => (AppColors.graySoft, AppColors.muted),
    AppTagTone.emergency => (AppColors.redSoft, AppColors.redInk),
    AppTagTone.insurance => (AppColors.insSoft, AppColors.blueInk),
    AppTagTone.info => (AppColors.blueSoft, AppColors.blueInk),
    AppTagTone.ok => (AppColors.greenSoft, AppColors.green),
    AppTagTone.warn => (AppColors.amberSoft, AppColors.amber),
    AppTagTone.dependant => (AppColors.dependantSoft, AppColors.dependant),
    AppTagTone.ad => (AppColors.card, AppColors.navy),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      height: large ? 26 : 22,
      padding: EdgeInsets.symmetric(
        horizontal: large ? AppSpacing.s10 : AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.tag),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [
          if (icon != null)
            AppIcon(icon!, color: fg, size: 12, filled: iconFilled),
          Text(
            label,
            style: AppText.caption.copyWith(
              color: fg,
              fontSize: large ? 12.5 : 11.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill segmented control (`.up-seg`), e.g. القادمة / مكتمل / تم الإلغاء.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.full = true,
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onChanged;

  /// `.up-seg.full`: segments share the width.
  final bool full;

  @override
  Widget build(BuildContext context) {
    final segments = [
      for (final (value, label) in options)
        _segment(value == selected, label, () => onChanged(value)),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [for (final s in segments) full ? Expanded(child: s) : s],
      ),
    );
  }

  Widget _segment(bool on, String label, VoidCallback onTap) {
    return Material(
      color: on ? AppColors.navy : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: AppSizes.touchMin,
          padding: EdgeInsets.symmetric(
            horizontal: full ? AppSpacing.s8 : AppSpacing.s24,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: on ? AppColors.onColor : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Square checkbox (`.up-box`), optionally with a label (`.up-check`).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? label;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: value ? AppColors.blue : AppColors.card,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: value ? AppColors.blue : AppColors.controlLine,
          width: 2,
        ),
      ),
      child: value
          ? const AppIcon(
              AppIcons.check,
              size: 16,
              strokeWidth: 3,
              color: AppColors.onColor,
            )
          : null,
    );
    return InkWell(
      onTap: () => onChanged(!value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: AppSpacing.s10,
          children: [
            box,
            if (label != null)
              Expanded(
                child: DefaultTextStyle.merge(
                  style: AppText.body.copyWith(fontSize: 13.5, height: 1.7),
                  child: label!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Round radio (`.up-radio`).
class AppRadio extends StatelessWidget {
  const AppRadio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: AppColors.card,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.blue : AppColors.controlLine,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.blue,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

/// Switch (`.up-tog`): 52x30.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? AppColors.blue : AppColors.controlLine,
            borderRadius: BorderRadius.circular(15),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 150),
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Radio row (`.up-who > .up-opt`): radio, label and an optional trailing
/// widget (e.g. relation tag). Inside sheets the demo uses the page colour.
class AppOption extends StatelessWidget {
  const AppOption({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.trailing,
    this.background = AppColors.card,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.blueSoft : background,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(
            color: selected ? AppColors.blue : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.controlH),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                AppRadio(selected: selected),
                Expanded(
                  child: Text(
                    label,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
