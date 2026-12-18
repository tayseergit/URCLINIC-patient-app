import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';
import '../l10n/l10n.dart';

/// Floating pill tab bar (`.up-tabs`): 16px from the bottom and sides.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  List<(String, String)> _items(BuildContext context) => [
    (AppIcons.home, context.l10n.commonTabHome),
    (AppIcons.calendar, context.l10n.commonTabAppointments),
    (AppIcons.user, context.l10n.commonTabProfile),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _items(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.all(AppSpacing.s16),
      child: Container(
        height: AppSizes.tabBarH,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: AppShadows.float,
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(child: _tab(i, items[i].$1, items[i].$2)),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i, String icon, String label) {
    final selected = i == index;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: () => onTap(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.s2,
          children: [
            Container(
              width: 54,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? AppColors.blueSoft : null,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                icon,
                color: selected ? AppColors.blue : AppColors.muted,
              ),
            ),
            Text(
              label,
              style: AppText.tab.copyWith(
                color: selected ? AppColors.blueInk : AppColors.muted,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
