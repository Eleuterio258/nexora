import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Escala tipografica da Nexora ERP.
///
/// - **Montserrat** (geometrica, larga) so nos titulos: da a identidade da
///   marca onde ha poucas palavras e tamanho para respirar.
/// - **Inter** (desenhada para ecra, x-height alta) em tudo o que se le ou
///   se toca: texto, etiquetas, campos, botoes, tabelas. Aguenta tamanhos
///   pequenos e tem algarismos tabulares para valores alinhados.
///
/// Alturas de linha em multiplos de 4px, para encaixar na grelha de 8px
/// (ver [AppSpacing]).
///
/// | Token      | Fonte      | Tam/Linha | Peso | Uso                               |
/// |------------|------------|----------:|-----:|-----------------------------------|
/// | display    | Montserrat | 28 / 36   | 700  | destaque raro (onboarding, KPI)   |
/// | headline   | Montserrat | 22 / 28   | 700  | titulo do ecra (1 por ecra)       |
/// | title      | Montserrat | 18 / 24   | 600  | titulo de seccao                  |
/// | subtitle   | Inter      | 16 / 24   | 600  | item de lista, nome, valor        |
/// | bodyLarge  | Inter      | 16 / 24   | 400  | texto de campos, paragrafo longo  |
/// | body       | Inter      | 14 / 20   | 400  | texto corrido                     |
/// | bodySmall  | Inter      | 13 / 20   | 400  | texto secundario, ajudas          |
/// | label      | Inter      | 13 / 16   | 600  | etiqueta de campo, cab. de tabela |
/// | button     | Inter      | 15 / 20   | 600  | botoes e links de accao           |
/// | caption    | Inter      | 12 / 16   | 500  | metadados, datas, validacao       |
abstract final class AppTypography {
  static const String headingFamily = 'Montserrat';
  static const String bodyFamily = 'Inter';

  /// Fonte por defeito da app (texto sem estilo explicito).
  static const String fontFamily = bodyFamily;

  // ── Titulos (Montserrat) ────────────────────────────────────────────
  static const TextStyle display = TextStyle(
    fontFamily: headingFamily,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AppColors.textDark,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: headingFamily,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.textDark,
  );

  static const TextStyle title = TextStyle(
    fontFamily: headingFamily,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: AppColors.textDark,
  );

  // ── Corpo e interface (Inter) ───────────────────────────────────────
  static const TextStyle subtitle = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
  );

  static const TextStyle body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textGray,
  );

  static const TextStyle label = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.textGray,
  );

  static const TextStyle button = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textGray,
  );

  /// A escala no TextTheme do Flutter: AppBar, ListTile, dialogos, campos,
  /// etc. seguem a mesma hierarquia sem estilos soltos em cada ecra.
  static const TextTheme textTheme = TextTheme(
    displaySmall: display,
    headlineSmall: headline,
    titleLarge: title,
    titleMedium: subtitle,
    titleSmall: label,
    bodyLarge: bodyLarge,
    bodyMedium: body,
    bodySmall: bodySmall,
    labelLarge: button,
    labelMedium: label,
    labelSmall: caption,
  );
}
