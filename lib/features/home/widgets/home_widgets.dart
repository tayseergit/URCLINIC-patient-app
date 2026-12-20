import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/home_feed.dart';
import '../../../core/l10n/l10n.dart';

/// "موعدك الجاي" card (`.up-next`).
class NextAppointmentCard extends StatelessWidget {
  const NextAppointmentCard({super.key, required this.appointment, this.onTap});

  final Appointment appointment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final r = BorderRadius.circular(AppRadius.xl);
    final whoStyle = AppText.body.copyWith(
      fontSize: 13.5,
      color: AppColors.inkSoft,
    );
    return Material(
      color: AppColors.sky,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.homeNextAppointment,
                      style: AppText.body.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blueInk,
                      ),
                    ),
                  ),
                  const AppIcon(
                    AppIcons.chevron,
                    size: 18,
                    color: AppColors.navy,
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.s10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Text(
                    ArDate.weekdayDayMonth(
                      a.dateTime,
                      lang: context.languageCode,
                    ),
                    style: AppText.title.copyWith(height: 1.3),
                  ),
                  Text(
                    ArDate.time(a.dateTime, lang: context.languageCode),
                    style: AppText.h2.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  if (a.doctorName != null)
                    Text(a.doctorName!, style: whoStyle),
                  Text(a.clinicLabel, style: whoStyle),
                  if (a.dependantName != null)
                    Text(
                      context.l10n.widgetPatientLine(a.dependantName!),
                      style: whoStyle.copyWith(
                        color: AppColors.dependant,
                        fontWeight: FontWeight.w600,
                      ),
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

/// Ad banner (`.up-banner`, 315x140) or image placeholder (`.ph`).
class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({super.key, required this.banner, this.onTap});

  final HomeBanner banner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ph = banner.text == null;
    final r = BorderRadius.circular(AppRadius.lg);
    return Semantics(
      label: ph ? banner.clinicLabel : null,
      child: Material(
        color: ph ? AppColors.blueSoft : AppColors.blueDeep,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: SizedBox(
            width: 315,
            height: AppSizes.bannerH,
            child: banner.imageUrl != null
                ? ClipRRect(
                    borderRadius: r,
                    child: Image.network(
                      banner.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: AppIcon(
                          AppIcons.tooth,
                          size: 44,
                          color: AppColors.placeholder,
                        ),
                      ),
                    ),
                  )
                : ph
                ? const Center(
                    child: AppIcon(
                      AppIcons.tooth,
                      size: 44,
                      strokeWidth: 1.4,
                      color: AppColors.placeholder,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppTag(context.l10n.homeAd, tone: AppTagTone.ad),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              banner.clinicLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.title.copyWith(
                                fontSize: 20,
                                color: AppColors.onColor,
                              ),
                            ),
                            Text(
                              banner.text!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body.copyWith(
                                fontSize: 13.5,
                                color: AppColors.onColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Page dots under the banners (`.up-dots`).
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.s6,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? AppColors.blue : AppColors.grab,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

/// "الأكثر بحثاً" item (`.up-most`): logo tile + clinic name.
class MostSearchedItem extends StatelessWidget {
  const MostSearchedItem({super.key, required this.clinic, this.onTap});

  final Clinic clinic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        width: 68,
        child: Column(
          spacing: AppSpacing.s6,
          children: [
            Container(
              width: AppSizes.logoTile,
              height: AppSizes.logoTile,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              alignment: Alignment.center,
              child: const AppIcon(
                AppIcons.tooth,
                color: AppColors.placeholder,
              ),
            ),
            Text(
              clinic.name,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSoft,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating "اسأل" button (`.up-ask`). No action in the demo.
class AskButton extends StatelessWidget {
  const AskButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blueDeep,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap ?? () {},
        child: Container(
          height: AppSizes.touchMin,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s6,
            children: [
              const AppIcon(AppIcons.chat, size: 18, color: AppColors.onColor),
              Text(
                context.l10n.homeAsk,
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
