import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Campo de codigo OTP: uma caixa por digito, 52px de altura, 44–56px de
/// largura (adapta-se ao espaco: 6 digitos cabem num ecra de 360dp),
/// espacadas 8px.
///
/// Por baixo ha UM unico TextField invisivel (nao um por caixa): o colar de
/// um codigo inteiro, o preenchimento automatico por SMS
/// ([AutofillHints.oneTimeCode]) e o apagar com backspace funcionam de
/// forma nativa, sem logica de saltar de caixa em caixa.
class AppOtpField extends StatefulWidget {
  const AppOtpField({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final int length;

  /// Chamado quando todos os digitos estao preenchidos.
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;

  /// Erro especifico ("Código incorrecto."), mostrado por baixo das caixas.
  final String? errorText;
  final bool enabled;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  static const double _boxHeight = 52;
  static const double _minBoxWidth = 44;
  static const double _maxBoxWidth = 56;
  static const double _preferredBoxWidth = 48;

  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    setState(() {});
    widget.onChanged?.call(v);
    if (v.length == widget.length) widget.onCompleted?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    final code = _ctrl.text;
    final hasError = widget.errorText != null;
    final focused = _focus.hasFocus;

    Widget box(int i, double width) {
      final filled = i < code.length;
      final active = focused && i == code.length.clamp(0, widget.length - 1);
      final borderColor = !widget.enabled
          ? AppColors.divider
          : hasError
          ? AppColors.error
          : active
          ? AppColors.primaryDark
          : filled
          ? AppColors.textGray
          : AppColors.fieldBorder;
      return Container(
        width: width,
        height: _boxHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: borderColor,
            width: active || hasError ? 2 : 1,
          ),
        ),
        child: Text(
          filled ? code[i] : '',
          style: AppTypography.title.copyWith(
            fontFamily: AppTypography.bodyFamily,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpacing.s8;
            final fit =
                (constraints.maxWidth - gap * (widget.length - 1)) /
                widget.length;
            final width = fit.isFinite
                ? fit.clamp(_minBoxWidth, _preferredBoxWidth)
                : _preferredBoxWidth;
            assert(width <= _maxBoxWidth);
            return Stack(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      box(i, width),
                    ],
                  ],
                ),
                // Campo real, invisivel, por cima das caixas: recebe toque,
                // teclado, colar e autofill.
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: _ctrl,
                      focusNode: _focus,
                      enabled: widget.enabled,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(widget.length),
                      ],
                      showCursor: false,
                      enableInteractiveSelection: false,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                      ),
                      onChanged: _onChanged,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            widget.errorText!,
            style: AppTypography.caption.copyWith(color: AppColors.errorText),
          ),
        ],
      ],
    );
  }
}
