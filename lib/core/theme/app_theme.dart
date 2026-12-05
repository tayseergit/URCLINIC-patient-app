import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.blue,
      onPrimary: AppColors.onColor,
      secondary: AppColors.navy,
      onSecondary: AppColors.onColor,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      error: AppColors.red,
      onError: AppColors.onColor,
      outline: AppColors.controlLine,
      outlineVariant: AppColors.divider,
    );

    final pill = WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
    );
    const btnSize = WidgetStatePropertyAll(Size(64, AppSizes.controlH));
    const btnPadding = WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: AppSpacing.s24),
    );

    OutlineInputBorder field(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c, width: 1.5),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.page,
      fontFamily: GoogleFonts.cairo().fontFamily,
      dividerColor: AppColors.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.navy,
        titleTextStyle: AppText.header,
      ),
      // `.up-btn` (primary, blue, pill)
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: btnSize,
          padding: btnPadding,
          shape: pill,
          textStyle: WidgetStatePropertyAll(AppText.button),
          backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled)
                  ? AppColors.graySoft
                  : AppColors.blue),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled)
                  ? AppColors.muted
                  : AppColors.onColor),
        ),
      ),
      // `.up-btn.ghost`
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: btnSize,
          padding: btnPadding,
          shape: pill,
          textStyle: WidgetStatePropertyAll(AppText.button),
          backgroundColor: const WidgetStatePropertyAll(AppColors.card),
          foregroundColor: const WidgetStatePropertyAll(AppColors.navy),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.controlLine, width: 1.5),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.blueInk),
          textStyle: WidgetStatePropertyAll(
            AppText.button.copyWith(color: AppColors.blueInk),
          ),
        ),
      ),
      // `.up-f input`
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        constraints: const BoxConstraints(minHeight: AppSizes.controlH),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        hintStyle: AppText.body.copyWith(color: AppColors.muted),
        labelStyle: AppText.label,
        border: field(AppColors.controlLine),
        enabledBorder: field(AppColors.controlLine),
        focusedBorder: field(AppColors.blue),
        errorBorder: field(AppColors.red),
        focusedErrorBorder: field(AppColors.red),
      ),
      // `.up-sheet`
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.overlay,
        showDragHandle: true,
        dragHandleColor: AppColors.grab,
        dragHandleSize: Size(40, 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      // `.up-dlg`
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        barrierColor: AppColors.overlay,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      // `.up-toast`
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: AppText.body.copyWith(
          color: AppColors.onColor,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
