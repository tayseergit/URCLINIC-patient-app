import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import '../utils/arabic_digits.dart';
import 'app_controls.dart';
import 'app_icon.dart';
import '../l10n/l10n.dart';

/// Pill chip (`.up-chip`). [on] = selected (blue-soft), [alert] = red.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    this.onTap,
    this.leading,
    this.trailing,
    this.on = false,
    this.alert = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onTap;
  final String? leading;
  final String? trailing;
  final bool on;
  final bool alert;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = alert
        ? (AppColors.red, AppColors.onColor)
        : on
        ? (AppColors.blueSoft, AppColors.blueInk)
        : (AppColors.card, AppColors.navy);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap ?? () {},
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s6,
              children: [
                if (leading != null) AppIcon(leading!, size: 16, color: fg),
                Text(
                  label,
                  style: AppText.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                if (trailing != null) AppIcon(trailing!, size: 16, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "فلتر" / "فلتر (٢)" label.
String filterLabel(BuildContext context, int count) => count == 0
    ? context.l10n.commonFilter
    : context.l10n.widgetFilterCount(context.digits(count));

/// Search field look-alike that opens search (`.up-search`).
class AppSearchBox extends StatelessWidget {
  const AppSearchBox({super.key, required this.placeholder, this.onTap});

  final String placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.pill);
    return Semantics(
      button: true,
      label: context.l10n.widgetSearch,
      child: Material(
        color: AppColors.card,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: onTap ?? () {},
          child: Container(
            height: 54,
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.s16,
              end: AppSpacing.s6,
            ),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                const AppIcon(AppIcons.search, color: AppColors.blue),
                Expanded(
                  child: Text(
                    placeholder,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dropdown menu with a check on the selected item (`.up-menu`), opened
/// under [anchor] at its end edge. Returns the picked value.
Future<T?> showAppMenu<T>(
  BuildContext anchor, {
  required List<(T, String)> items,
  required T? selected,
}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final overlay =
      Overlay.of(anchor, rootOverlay: true).context.findRenderObject()!
          as RenderBox;
  final topLeft = box.localToGlobal(
    Offset(0, box.size.height + AppSpacing.s6),
    ancestor: overlay,
  );
  final rect = RelativeRect.fromRect(
    topLeft & Size(box.size.width, 0),
    Offset.zero & overlay.size,
  );
  return showMenu<T>(
    context: anchor,
    position: rect,
    color: AppColors.card,
    elevation: 8,
    shadowColor: const Color(0x24003C5A),
    constraints: const BoxConstraints(minWidth: 224, maxWidth: 224),
    menuPadding: const EdgeInsets.all(AppSpacing.s6),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    items: [
      for (final (value, label) in items)
        PopupMenuItem<T>(
          value: value,
          padding: EdgeInsets.zero,
          height: AppSizes.touchMin,
          child: _MenuRow(label: label, selected: value == selected),
        ),
    ],
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.touchMin,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: selected ? AppColors.blueSoft : null,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        spacing: AppSpacing.s10,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.body.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.blueInk : AppColors.ink,
              ),
            ),
          ),
          if (selected)
            const AppIcon(
              AppIcons.check,
              size: 18,
              strokeWidth: 2.2,
              color: AppColors.blue,
            ),
        ],
      ),
    );
  }
}

/// Filter option row (`.up-opt.up-fopt`): title/subtitle + checkbox,
/// optional chevron for expandable options.
class AppFilterOption extends StatelessWidget {
  const AppFilterOption({
    super.key,
    required this.title,
    required this.checked,
    required this.onTap,
    this.subtitle,
    this.expanded,
  });

  final String title;
  final String? subtitle;
  final bool checked;
  final VoidCallback onTap;

  /// Non-null shows a chevron (down / up).
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    return Material(
      color: checked ? AppColors.blueSoft : AppColors.page,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(
          color: checked ? AppColors.blue : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s10,
            ),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle != null)
                        Text(subtitle!, style: AppText.caption),
                    ],
                  ),
                ),
                if (expanded != null)
                  AppIcon(
                    expanded! ? AppIcons.chevronUp : AppIcons.chevronDown,
                    size: 20,
                    color: AppColors.blue,
                  ),
                IgnorePointer(
                  child: AppCheckbox(value: checked, onChanged: (_) {}),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsible group in a filter sheet (`.up-acc`): title, blue count
/// badge, chevron; [child] shows when expanded.
class AppAccordion extends StatelessWidget {
  const AppAccordion({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.count = 0,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.page,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppSizes.controlH),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: Row(
                spacing: AppSpacing.s8,
                children: [
                  Expanded(child: Text(title, style: AppText.bodyStrong)),
                  if (count > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        count.arDigits,
                        style: AppText.caption.copyWith(
                          color: AppColors.onColor,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                  AppIcon(
                    expanded ? AppIcons.chevronUp : AppIcons.chevronDown,
                    size: 20,
                    color: AppColors.blue,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                0,
                AppSpacing.s16,
                AppSpacing.s12,
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// Checkbox row inside an accordion (`.up-acc .o`).
class AppCheckRow extends StatelessWidget {
  const AppCheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.boxFirst = true,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;

  /// Box before the label (offers filter) or after it (insurance list).
  final bool boxFirst;

  @override
  Widget build(BuildContext context) {
    final text = Expanded(child: Text(label, style: AppText.body));
    final box = IgnorePointer(
      child: AppCheckbox(value: checked, onChanged: (_) {}),
    );
    return InkWell(
      onTap: () => onChanged(!checked),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
        child: Row(
          spacing: AppSpacing.s10,
          children: boxFirst ? [box, text] : [text, box],
        ),
      ),
    );
  }
}

/// Small pill search input inside an accordion (`.up-acc .in input`).
class AppMiniSearch extends StatelessWidget {
  const AppMiniSearch({super.key, required this.hint, this.onChanged});

  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: const BorderSide(color: AppColors.controlLine, width: 1.5),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s6),
      child: SizedBox(
        height: AppSizes.touchMin,
        child: TextField(
          onChanged: onChanged,
          style: AppText.body,
          decoration: InputDecoration(
            hintText: hint,
            constraints: const BoxConstraints(maxHeight: AppSizes.touchMin),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editable search field (`.up-search` with input): pill, blue ring when
/// focused.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.autofocus = false,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        height: 54,
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.s16,
          end: AppSpacing.s6,
        ),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: _focus.hasFocus ? AppColors.blue : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          spacing: AppSpacing.s10,
          children: [
            const AppIcon(AppIcons.search, color: AppColors.blue),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                textInputAction: TextInputAction.search,
                textAlignVertical: TextAlignVertical.center,
                style: AppText.body,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppText.body.copyWith(color: AppColors.muted),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
