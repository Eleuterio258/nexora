import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Tema global da Nexora ERP: os componentes (botoes, campos, AppBar,
/// snackbars, dialogos, divisores) ficam definidos aqui uma vez, para que
/// cada ecra nao reinvente estilos e o produto fique consistente.
///
/// Principios:
/// - Verde da marca com contraste: accoes usam [AppColors.primaryDark]
///   (branco sobre #047857 = 5.5:1). O #10B981 fica para acentos e estados.
/// - Planos: sem elevacao em botoes/AppBar; separacao por divisores e
///   espacamento, nao por sombras.
/// - Controlos com 48px de altura minima (alvo de toque) e cantos de 8px.
abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primaryDark,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryLight,
      onPrimaryContainer: AppColors.primaryDark,
      secondary: AppColors.primary,
      error: AppColors.errorText,
      onError: AppColors.onError,
      surface: AppColors.surface,
      onSurface: AppColors.textDark,
      onSurfaceVariant: AppColors.textGray,
      outline: AppColors.outline,
      outlineVariant: AppColors.divider,
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    const controlSize = Size(64, AppSpacing.buttonHeight);
    const controlPadding = EdgeInsets.symmetric(horizontal: AppSpacing.s24);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: AppColors.surface,

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: AppTypography.title,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.onPrimary,
          minimumSize: controlSize,
          padding: controlPadding,
          shape: controlShape,
          textStyle: AppTypography.button,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          minimumSize: controlSize,
          padding: controlPadding,
          shape: controlShape,
          textStyle: AppTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textDark,
          side: const BorderSide(color: AppColors.outline),
          minimumSize: controlSize,
          padding: controlPadding,
          shape: controlShape,
          textStyle: AppTypography.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          minimumSize: const Size(AppSpacing.s48, AppSpacing.s48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          shape: controlShape,
          textStyle: AppTypography.button,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        // 14 + 24 (linha do bodyLarge) + 14 = 52px (ver AppTextField).
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: 14,
        ),
        hintStyle: AppTypography.bodyLarge.copyWith(color: AppColors.textMuted),
        labelStyle: AppTypography.label,
        floatingLabelStyle: AppTypography.label.copyWith(
          color: AppColors.primaryDark,
        ),
        errorStyle: AppTypography.caption.copyWith(color: AppColors.errorText),
        border: inputBorder(AppColors.fieldBorder),
        enabledBorder: inputBorder(AppColors.fieldBorder),
        disabledBorder: inputBorder(AppColors.divider),
        focusedBorder: inputBorder(AppColors.primaryDark, 2),
        errorBorder: inputBorder(AppColors.error),
        focusedErrorBorder: inputBorder(AppColors.error, 2),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.outline,
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textDark,
        contentTextStyle: AppTypography.body.copyWith(
          color: AppColors.textLight,
        ),
        actionTextColor: AppColors.primaryLight,
        shape: controlShape,
        elevation: 0,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: controlShape,
        titleTextStyle: AppTypography.title,
        contentTextStyle: AppTypography.body,
      ),

      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        minVerticalPadding: AppSpacing.s8,
        titleTextStyle: AppTypography.subtitle,
        subtitleTextStyle: AppTypography.bodySmall,
        iconColor: AppColors.textGray,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryDark,
        linearTrackColor: AppColors.primaryLight,
      ),
    );
  }
}
