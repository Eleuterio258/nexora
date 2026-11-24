import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../l10n/strings.dart';

/// Tipo de conteudo do campo: define teclado, autocorreccao, capitalizacao
/// e, no caso da palavra-passe, o unico icone permitido (mostrar/ocultar).
/// Altura do campo. [regular] para formularios; [compact] para filtros,
/// tabelas e barras de ferramentas onde o espaco vertical conta.
enum AppFieldSize { regular, compact }

enum AppFieldType {
  text,
  name,
  email,
  phone,
  number,
  decimal,
  password,
  multiline,
}

/// Campo de texto do design system da Nexora ERP.
///
/// Regras que este componente garante (em vez de cada ecra configurar um
/// TextFormField a sua maneira):
/// - Etiqueta persistente por cima do campo; o placeholder e so exemplo.
/// - Cantos de 8px, sem sombra, contorno subtil mas visivel (3.2:1).
/// - Alturas (especificacao do design system):
///   | Tamanho / tipo         | Altura                         |
///   |------------------------|--------------------------------|
///   | regular (por defeito)  | 52px — igual aos botoes        |
///   | compact                | 44px — filtros, tabelas        |
///   | palavra-passe          | 52px (igual ao regular)        |
///   | multiline              | 3–5 linhas = 100–148px         |
///   Largura: 100% do espaco disponivel.
/// - Sem icones decorativos: so a palavra-passe tem o botao mostrar/ocultar.
/// - Teclado adequado ao [type].
/// - Estados distintos:
///
/// | Estado      | Contorno                 | Fundo          | Etiqueta     |
/// |-------------|--------------------------|----------------|--------------|
/// | normal      | fieldBorder 1px          | branco         | cinza        |
/// | focado      | primaryDark 2px          | branco         | primaryDark  |
/// | preenchido  | textGray 1px             | branco         | cinza        |
/// | invalido    | error 1px (2px em foco)  | branco         | errorText    |
/// | desactivado | divider 1px              | branco         | atenuada     |
/// | so leitura  | sem contorno             | surfaceVariant | cinza        |
///
/// A mensagem de erro aparece por baixo do proprio campo e deve ser
/// especifica ("E-mail invalido."), nunca generica ("Campo invalido.").
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helper,
    this.type = AppFieldType.text,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.labelTrailing,
    this.size = AppFieldSize.regular,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;

  /// Exemplo de formato (ex.: "nome@empresa.co.mz"), nao substitui a label.
  final String? hint;

  /// Ajuda permanente por baixo do campo (formato, regras).
  final String? helper;

  final AppFieldType type;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;

  /// Marca a etiqueta com "*". A validacao continua a cargo do [validator].
  final bool required;

  /// Accao alinhada a direita da etiqueta (ex.: "Esqueceste-te?").
  final Widget? labelTrailing;

  final AppFieldSize size;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

/// Alturas dos campos de uma linha: padding vertical + 24 (linha do texto).
const double _fieldHeightRegular = 52; // 14 + 24 + 14
const double _fieldHeightCompact = 44; // 10 + 24 + 10

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  late final TextEditingController _ctrl =
      widget.controller ?? TextEditingController(text: widget.initialValue);

  bool _obscured = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _ctrl.addListener(_rebuild);
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _ctrl.removeListener(_rebuild);
    if (widget.focusNode == null) _focus.dispose();
    if (widget.controller == null) _ctrl.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// Guarda o ultimo erro para colorir a etiqueta; o TextFormField continua
  /// a mostrar a mensagem por baixo do campo.
  String? _validate(String? value) {
    final error = widget.validator?.call(value);
    if (error != _error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _error = error);
      });
    }
    return error;
  }

  // ── Mapeamento do tipo para teclado/comportamento ───────────────────────
  TextInputType get _keyboard => switch (widget.type) {
    AppFieldType.email => TextInputType.emailAddress,
    AppFieldType.phone => TextInputType.phone,
    AppFieldType.number => TextInputType.number,
    AppFieldType.decimal => const TextInputType.numberWithOptions(
      decimal: true,
    ),
    AppFieldType.password => TextInputType.visiblePassword,
    AppFieldType.multiline => TextInputType.multiline,
    AppFieldType.name => TextInputType.name,
    AppFieldType.text => TextInputType.text,
  };

  bool get _autocorrect => switch (widget.type) {
    AppFieldType.text || AppFieldType.multiline => true,
    _ => false,
  };

  TextCapitalization get _capitalization => switch (widget.type) {
    AppFieldType.name => TextCapitalization.words,
    AppFieldType.text || AppFieldType.multiline => TextCapitalization.sentences,
    _ => TextCapitalization.none,
  };

  List<TextInputFormatter>? get _formatters {
    final base = widget.inputFormatters ?? const <TextInputFormatter>[];
    return switch (widget.type) {
      AppFieldType.number => [FilteringTextInputFormatter.digitsOnly, ...base],
      AppFieldType.phone => [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
        ...base,
      ],
      _ => widget.inputFormatters,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isPassword = widget.type == AppFieldType.password;
    final isMultiline = widget.type == AppFieldType.multiline;
    final focused = _focus.hasFocus && widget.enabled && !widget.readOnly;
    final hasError = _error != null;
    final filled = _ctrl.text.isNotEmpty;
    final fieldHeight = widget.size == AppFieldSize.compact
        ? _fieldHeightCompact
        : _fieldHeightRegular;

    final labelColor = !widget.enabled
        ? AppColors.disabledText
        : hasError
        ? AppColors.errorText
        : focused
        ? AppColors.primaryDark
        : AppColors.textGray;

    final restingBorder = widget.readOnly
        ? Colors.transparent
        : filled
        ? AppColors.textGray
        : AppColors.fieldBorder;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Etiqueta persistente ──────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: widget.label,
                  children: [
                    if (widget.required)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: AppColors.errorText),
                      ),
                  ],
                ),
                style: AppTypography.label.copyWith(color: labelColor),
              ),
            ),
            if (widget.labelTrailing != null) widget.labelTrailing!,
          ],
        ),
        const SizedBox(height: AppSpacing.s8),

        // ── Campo ─────────────────────────────────────────────────────
        TextFormField(
          controller: _ctrl,
          focusNode: _focus,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          keyboardType: _keyboard,
          textInputAction:
              widget.textInputAction ??
              (isMultiline ? TextInputAction.newline : null),
          textCapitalization: _capitalization,
          autocorrect: _autocorrect,
          enableSuggestions: !isPassword,
          obscureText: isPassword && _obscured,
          autofillHints: widget.autofillHints,
          inputFormatters: _formatters,
          maxLength: widget.maxLength,
          // 3–5 linhas: 14 + 3x24 + 14 = 100px ate 14 + 5x24 + 14 = 148px.
          minLines: isMultiline ? 3 : 1,
          maxLines: isMultiline ? 5 : 1,
          validator: _validate,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          style: AppTypography.bodyLarge.copyWith(
            color: widget.enabled ? AppColors.textDark : AppColors.disabledText,
          ),
          cursorColor: AppColors.primaryDark,
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.helper,
            helperMaxLines: 2,
            errorMaxLines: 2,
            hintStyle: AppTypography.bodyLarge.copyWith(
              color: AppColors.textMuted,
            ),
            helperStyle: AppTypography.caption,
            errorStyle: AppTypography.caption.copyWith(
              color: AppColors.errorText,
            ),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.s16 - 4,
              vertical: (fieldHeight - 24) / 2,
            ),
            filled: true,
            fillColor: widget.readOnly
                ? AppColors.surfaceVariant
                : AppColors.surface,
            enabledBorder: border(restingBorder),
            focusedBorder: widget.readOnly
                ? border(Colors.transparent)
                : border(AppColors.primaryDark, 2),
            disabledBorder: border(AppColors.divider),
            errorBorder: border(AppColors.error),
            focusedErrorBorder: border(AppColors.error, 2),
            counterStyle: AppTypography.caption,
            suffixIcon: isPassword
                ? IconButton(
                    tooltip: _obscured
                        ? AppStrings.of(context).loginShowPassword
                        : AppStrings.of(context).loginHidePassword,
                    onPressed: widget.enabled
                        ? () => setState(() => _obscured = !_obscured)
                        : null,
                    // O IconButton pede 48x48 por defeito e esticava este
                    // campo para 48px (os outros tem 44). Fica 48 de largura
                    // (toque confortavel) por 44 de altura, a do campo.
                    style: IconButton.styleFrom(
                      fixedSize: Size(AppSpacing.s48, fieldHeight),
                      minimumSize: Size(AppSpacing.s48, fieldHeight),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                  )
                : null,
            suffixIconConstraints: BoxConstraints(
              minWidth: AppSpacing.s48,
              minHeight: fieldHeight,
              maxHeight: fieldHeight,
            ),
          ),
        ),
      ],
    );
  }
}
