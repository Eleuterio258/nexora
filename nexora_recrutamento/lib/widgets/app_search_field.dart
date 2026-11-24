import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Campo de pesquisa do design system: 48px de altura, largura adaptavel.
///
/// Diferente do [AppTextField]: nao tem etiqueta por cima (o icone de lupa e
/// o placeholder identificam-no — padrao universal de pesquisa), e os dois
/// icones tem funcao: a lupa identifica, o "x" limpa (so aparece com texto).
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
  });

  /// Diz o que se pesquisa ("Pesquisar vagas ou localização"). E tambem o
  /// nome acessivel do campo.
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  static const double _height = 48; // 12 + 24 + 12

  late final TextEditingController _ctrl =
      widget.controller ?? TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_rebuild);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_rebuild);
    if (widget.controller == null) _ctrl.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _ctrl.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return SizedBox(
      height: _height,
      child: TextField(
        controller: _ctrl,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        style: AppTypography.bodyLarge,
        cursorColor: AppColors.primaryDark,
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: AppTypography.bodyLarge.copyWith(
            color: AppColors.textMuted,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          filled: true,
          fillColor: AppColors.surface,
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: AppColors.textMuted,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: AppSpacing.s40,
            minHeight: _height,
          ),
          suffixIcon: _ctrl.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar pesquisa',
                  onPressed: _clear,
                  style: IconButton.styleFrom(
                    fixedSize: const Size(AppSpacing.s48, _height),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(
                    Icons.close,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: AppSpacing.s48,
            minHeight: _height,
            maxHeight: _height,
          ),
          enabledBorder: border(AppColors.fieldBorder),
          focusedBorder: border(AppColors.primaryDark, 2),
          border: border(AppColors.fieldBorder),
        ),
      ),
    );
  }
}
