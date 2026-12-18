import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../home/widgets/home_widgets.dart';
import '../../../core/l10n/l10n.dart';

/// Photo gallery (`.up-gallery`): swipeable placeholders, back button,
/// "١ / ٤" counter and dots.
class ClinicGallery extends StatefulWidget {
  const ClinicGallery({
    super.key,
    required this.count,
    this.urls = const [],
    this.onBack,
  });

  final int count;

  /// Image of each page; empty = blue placeholder pages.
  final List<String> urls;
  final VoidCallback? onBack;

  @override
  State<ClinicGallery> createState() => _ClinicGalleryState();
}

class _ClinicGalleryState extends State<ClinicGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final n = widget.count == 0 ? 1 : widget.count;
    return Semantics(
      image: true,
      label:
          '${context.l10n.clinicPhotos}, ${context.pageCounter(_index + 1, n)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: SizedBox(
          height: 210,
          child: Stack(
            children: [
              PageView.builder(
                itemCount: n,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => i < widget.urls.length
                    ? Image.network(
                        widget.urls[i],
                        fit: BoxFit.cover,
                        // Same placeholder while loading and when it fails.
                        loadingBuilder: (_, child, progress) => progress == null
                            ? child
                            : const _GalleryPlaceholder(),
                        errorBuilder: (_, _, _) => const _GalleryPlaceholder(),
                      )
                    : const _GalleryPlaceholder(),
              ),
              PositionedDirectional(
                top: AppSpacing.s12,
                start: AppSpacing.s12,
                child: AppIconButton(
                  icon: AppIcons.back,
                  semanticLabel: context.l10n.commonBack,
                  size: 46,
                  background: AppColors.card,
                  color: AppColors.navy,
                  onTap: widget.onBack,
                ),
              ),
              if (widget.count > 0) ...[
                PositionedDirectional(
                  top: AppSpacing.s12,
                  end: AppSpacing.s12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s10,
                      vertical: AppSpacing.s2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.overlay,
                      borderRadius: BorderRadius.circular(AppRadius.tag),
                    ),
                    child: Text(
                      context.pageCounter(_index + 1, n),
                      style: AppText.caption.copyWith(
                        color: AppColors.onColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: AppSpacing.s12,
                  child: PageDots(count: n, index: _index),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Light-blue page with a tooth, shown when a gallery image is missing.
class _GalleryPlaceholder extends StatelessWidget {
  const _GalleryPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.blueSoft,
      child: Center(
        child: AppIcon(
          AppIcons.tooth,
          size: 44,
          strokeWidth: 1.4,
          color: AppColors.placeholder,
        ),
      ),
    );
  }
}

/// Logo tile overlapping the gallery (`.up-clogo`).
class ClinicLogo extends StatelessWidget {
  const ClinicLogo({super.key, this.url});

  /// Null = tooth placeholder.
  final String? url;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: context.l10n.clinicLogo,
      child: Container(
        width: 64 + 8,
        height: 64 + 8,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.page,
          borderRadius: BorderRadius.circular(AppRadius.md + 4),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          child: url == null
              ? const AppIcon(
                  AppIcons.tooth,
                  size: 32,
                  strokeWidth: 1.4,
                  color: AppColors.placeholder,
                )
              : Image.network(
                  url!,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const AppIcon(
                    AppIcons.tooth,
                    size: 32,
                    strokeWidth: 1.4,
                    color: AppColors.placeholder,
                  ),
                ),
        ),
      ),
    );
  }
}

/// One of the four outlined action buttons (`.up-acts4 button`).
class ClinicAction extends StatelessWidget {
  const ClinicAction({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: const BorderSide(color: AppColors.blue, width: 1.5),
      ),
      child: InkWell(
        borderRadius: r,
        onTap: onTap ?? () {},
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s6,
            vertical: AppSpacing.s8,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.s2,
            children: [
              AppIcon(icon, filled: true, size: 20, color: AppColors.blue),
              Text(
                label,
                maxLines: 1,
                style: AppText.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: AppColors.blue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red emergency card (`.up-emg`) with "احجز الحين".
class EmergencyCard extends StatelessWidget {
  const EmergencyCard({super.key, this.onBook});

  final VoidCallback? onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0x29FFFFFF),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon(AppIcons.siren, color: AppColors.onColor),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.commonEmergency,
                  style: AppText.h2.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onColor,
                  ),
                ),
                Text(
                  context.l10n.clinicEmergencyHint,
                  style: AppText.caption.copyWith(color: AppColors.onColor),
                ),
              ],
            ),
          ),
          SizedBox(
            height: AppSizes.touchMin,
            child: AppButton(
              context.l10n.clinicBookNow,
              variant: AppButtonVariant.white,
              small: true,
              expand: false,
              onPressed: onBook,
            ),
          ),
        ],
      ),
    );
  }
}
