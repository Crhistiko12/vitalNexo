import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final TextTheme textTheme = AppTypography.textTheme;
    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.sage400,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.sage400,
          onPrimary: AppColors.ivory,
          primaryContainer: AppColors.sage100,
          onPrimaryContainer: AppColors.sage800,
          secondary: AppColors.gold,
          onSecondary: AppColors.ink,
          secondaryContainer: AppColors.goldLight,
          onSecondaryContainer: AppColors.goldDark,
          tertiary: AppColors.info,
          onTertiary: AppColors.ivory,
          error: AppColors.error,
          onError: AppColors.ivory,
          errorContainer: AppColors.error.withValues(alpha: 0.12),
          onErrorContainer: AppColors.error,
          surface: AppColors.ivorySoft,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.inkSoft,
          outline: AppColors.divider,
          outlineVariant: AppColors.divider,
          shadow: AppColors.shadow,
          inverseSurface: AppColors.sage800,
          onInverseSurface: AppColors.ivory,
          inversePrimary: AppColors.sage200,
          surfaceTint: AppColors.transparent,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.ivory,
      canvasColor: AppColors.ivory,
      dividerColor: AppColors.divider,
      textTheme: textTheme,
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: AppColors.transparent,
        surfaceTintColor: AppColors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.ink,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: AppColors.sage600),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.sage400,
          foregroundColor: AppColors.ivory,
          disabledBackgroundColor: AppColors.sage200,
          disabledForegroundColor: AppColors.ivory,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.sage600,
          disabledForegroundColor: AppColors.warmGray,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: const BorderSide(color: AppColors.sage200),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.sage600,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.ivorySoft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.warmGray),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: AppColors.sage600,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.warmGray),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.error),
        prefixIconColor: AppColors.warmGray,
        suffixIconColor: AppColors.sage600,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.sage400, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          return states.contains(WidgetState.selected)
              ? AppColors.ivory
              : AppColors.warmGray;
        }),
        trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          return states.contains(WidgetState.selected)
              ? AppColors.sage400
              : AppColors.sage100;
        }),
        trackOutlineColor: WidgetStateProperty.all(AppColors.sage200),
      ),
      cardTheme: CardThemeData(
        color: AppColors.ivorySoft,
        surfaceTintColor: AppColors.transparent,
        shadowColor: AppColors.shadow,
        elevation: 3,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.sage700,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.ivory,
        ),
        actionTextColor: AppColors.goldLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        insetPadding: const EdgeInsets.all(16),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.sage600, size: 22),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.sage400,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.sage500,
        selectionColor: AppColors.sage200,
        selectionHandleColor: AppColors.sage500,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.sage800,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: AppColors.ivory),
      ),
      visualDensity: VisualDensity.standard,
    );
  }
}
