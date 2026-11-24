import 'package:flutter/material.dart';

/// Design tokens baseados no guia de mockups E258Tech.
/// Material Design 3, identidade Emerald Green, layout sem bordas.
class AppColors {
  AppColors._();

  // ── Primárias ──────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF10B981);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryDark = Color(0xFF047857);
  static const Color primaryLight = Color(0xFFD1FAE5);
  static const Color mintContainer = Color(0xFFF0FDF4);

  // ── Superfícies ────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // ── Texto ──────────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF111827);
  static const Color textGray = Color(0xFF374151);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF111827);

  /// Texto atenuado (placeholders, metadados) — 4.8:1 sobre branco (AA).
  /// Usar em vez de [disabledText] (#9CA3AF, 2.5:1) sempre que for legivel.
  static const Color textMuted = Color(0xFF6B7280);

  /// Texto de erro — 6.5:1 sobre branco. [error] (#EF4444, 3.8:1) fica para
  /// bordas, icones e barras, onde o requisito de contraste e menor.
  static const Color errorText = Color(0xFFB91C1C);

  /// Contorno de campos de formulario — 3.2:1 sobre branco (WCAG 1.4.11,
  /// componentes de interface). [outline] (#E5E7EB, 1.2:1) fica para
  /// divisores, onde nao identifica um controlo.
  static const Color fieldBorder = Color(0xFF8A919B);

  // ── Estados ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFEF4444);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // ── Feedback: tons para icones/barras/titulos com contraste >= 4.5:1 ──────
  // (os tons base acima, sobretudo warning #F59E0B a 2.2:1, nao chegam
  // para icones e texto sobre branco).
  static const Color successStrong = Color(0xFF047857); // 5.5:1
  static const Color warningStrong = Color(0xFFB45309); // 5.0:1
  static const Color infoStrong = Color(0xFF1D4ED8); // 6.7:1

  // Versoes claras para usar sobre o fundo escuro do toast (#111827).
  static const Color successOnDark = Color(0xFF34D399);
  static const Color errorOnDark = Color(0xFFF87171);
  static const Color warningOnDark = Color(0xFFFBBF24);
  static const Color infoOnDark = Color(0xFF60A5FA);

  // ── Neutros ────────────────────────────────────────────────────────────────
  static const Color outline = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF3F4F6);
  static const Color disabled = Color(0xFFD1D5DB);
  static const Color disabledText = Color(0xFF9CA3AF);
}
