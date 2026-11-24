import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Hierarquia de accoes. Regra: no maximo UM [primary] por area de ecra.
enum AppButtonVariant {
  /// Accao principal do ecra/fluxo (Guardar, Entrar, Candidatar-me).
  primary,

  /// Alternativa ao lado da principal (Cancelar num formulario, Exportar).
  secondary,

  /// Baixa prioridade: links de accao, "Ver detalhes", "Tentar novamente".
  tertiary,

  /// Accao perigosa e irreversivel, confirmada (Eliminar, Terminar sessao).
  destructive,
}

/// Tamanhos. Sem "large": botoes grandes competem com o conteudo.
enum AppButtonSize {
  /// 52px — formularios e barras de accao (tamanho que a app ja usava).
  medium,

  /// 36px visuais (alvo de toque continua 48px) — dentro de listas/cartoes.
  small,
}

/// Botao do design system da Nexora ERP.
///
/// Altura: 52px (medium) / 36px (small), como os botoes que a app ja tinha.
///
/// | Variante    | Default                  | Hover / Pressed       | Disabled            |
/// |-------------|--------------------------|-----------------------|---------------------|
/// | primary     | primaryDark + branco     | escurece 8% / 14%     | cinza + texto atenuado |
/// | secondary   | branco + contorno 3.2:1  | fundo cinza claro     | contorno/texto atenuados |
/// | tertiary    | transparente + verde     | fundo verde claro     | texto atenuado      |
/// | destructive | vermelho escuro + branco | escurece 8% / 14%     | cinza + texto atenuado |
///
/// - Focus (teclado): anel de 2px fora do botao, sem mexer no layout.
/// - Loading: spinner no lugar do texto, largura mantida (nao "salta"),
///   toques ignorados.
/// - Sem sombras, gradientes nem "pilulas": cantos de 8px, feedback so por
///   mudanca de cor (sem animacoes extra).
/// - [inverse]: para tertiary sobre fundos de cor (cabecalhos verdes).
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.inverse = false,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.primary,
       inverse = false;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.secondary,
       inverse = false;

  const AppButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.inverse = false,
  }) : variant = AppButtonVariant.tertiary;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.destructive,
       inverse = false;

  final String label;

  /// `null` = desactivado.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;

  /// Icone a esquerda do texto — so quando ajuda a reconhecer a accao.
  final IconData? icon;
  final bool loading;

  /// Ocupa toda a largura disponivel (accao principal em telemovel).
  final bool expand;
  final bool inverse;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _focused = false;

  bool get _small => widget.size == AppButtonSize.small;

  ButtonStyle _style() {
    final height = _small
        ? AppSpacing.buttonHeightSmall
        : AppSpacing.buttonHeight;
    final hPad = _small ? AppSpacing.s16 - 4 : AppSpacing.s16 + 4;
    final text = _small
        ? AppTypography.button.copyWith(fontSize: 14)
        : AppTypography.button;

    final (Color bg, Color fg, Color? border) = switch (widget.variant) {
      AppButtonVariant.primary => (
        AppColors.primaryDark,
        AppColors.onPrimary,
        null,
      ),
      AppButtonVariant.destructive => (
        AppColors.errorText,
        AppColors.onError,
        null,
      ),
      AppButtonVariant.secondary => (
        AppColors.surface,
        AppColors.textDark,
        AppColors.fieldBorder,
      ),
      AppButtonVariant.tertiary => (
        Colors.transparent,
        widget.inverse ? Colors.white : AppColors.primaryDark,
        null,
      ),
    };

    final filled =
        widget.variant == AppButtonVariant.primary ||
        widget.variant == AppButtonVariant.destructive;

    // Overlay: escurece botoes cheios; tinge os transparentes/brancos.
    final overlayBase = filled
        ? Colors.black
        : widget.variant == AppButtonVariant.tertiary
        ? (widget.inverse ? Colors.white : AppColors.primaryDark)
        : AppColors.textDark;

    return ButtonStyle(
      // Altura vem do minimo (padding vertical = 0); largura segue o texto,
      // ou a do pai quando [expand].
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      padding: WidgetStatePropertyAll(
        widget.variant == AppButtonVariant.tertiary
            ? EdgeInsets.symmetric(horizontal: hPad - 8)
            : EdgeInsets.symmetric(horizontal: hPad),
      ),
      // Alvo de toque minimo de 48px mesmo no tamanho small.
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      textStyle: WidgetStatePropertyAll(text),
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled) && !widget.loading) {
          return filled ? AppColors.surfaceVariant : bg;
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled) && !widget.loading) {
          return widget.inverse
              ? Colors.white.withValues(alpha: 0.5)
              : AppColors.disabledText;
        }
        return fg;
      }),
      side: WidgetStateProperty.resolveWith((s) {
        if (border == null) return BorderSide.none;
        return BorderSide(
          color: s.contains(WidgetState.disabled) ? AppColors.outline : border,
        );
      }),
      overlayColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.pressed)) {
          return overlayBase.withValues(alpha: filled ? 0.14 : 0.10);
        }
        if (s.contains(WidgetState.hovered)) {
          return overlayBase.withValues(alpha: filled ? 0.08 : 0.06);
        }
        // Focus e mostrado pelo anel exterior, nao por overlay.
        return Colors.transparent;
      }),
      splashFactory: NoSplash.splashFactory,
      mouseCursor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
      animationDuration: const Duration(milliseconds: 100),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spinnerColor = switch (widget.variant) {
      AppButtonVariant.primary || AppButtonVariant.destructive => Colors.white,
      AppButtonVariant.secondary => AppColors.textDark,
      AppButtonVariant.tertiary =>
        widget.inverse ? Colors.white : AppColors.primaryDark,
    };
    final iconSize = _small ? 16.0 : 20.0;

    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: iconSize),
          const SizedBox(width: AppSpacing.s8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    // Loading: o texto fica invisivel (mantem a largura) e o spinner por cima.
    final child = widget.loading
        ? Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: 0, child: labelRow),
              SizedBox(
                width: iconSize,
                height: iconSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: spinnerColor,
                ),
              ),
            ],
          )
        : labelRow;

    final button = Semantics(
      button: true,
      enabled: widget.onPressed != null && !widget.loading,
      label: widget.loading ? '${widget.label}…' : null,
      child: TextButton(
        onPressed: widget.loading ? () {} : widget.onPressed,
        onFocusChange: (f) => setState(() => _focused = f),
        style: _style(),
        child: child,
      ),
    );

    final ringColor = widget.inverse ? Colors.white : AppColors.primaryDark;

    // Anel de foco fora do botao (WCAG 2.4.7), sem alterar o layout.
    final withFocus = Stack(
      // passthrough: com [expand], a largura total do pai chega ao botao
      // (o fit por defeito, loose, encolhia-o a largura do texto).
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        button,
        if (_focused)
          Positioned(
            left: -3,
            top: -3,
            right: -3,
            bottom: -3,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md + 3),
                  border: Border.all(color: ringColor, width: 2),
                ),
              ),
            ),
          ),
      ],
    );

    return widget.expand
        ? SizedBox(width: double.infinity, child: withFocus)
        : withFocus;
  }
}

/// Botao so de icone, consistente em toda a app.
///
/// - Icone de 24px numa area de 48px (o tamanho que a app ja usava).
/// - [tooltip] obrigatorio: e o nome acessivel (leitores de ecra) e a dica
///   no hover — um icone sozinho nunca e auto-explicativo para todos.
/// - [inverse] para usar sobre cabecalhos de cor.
/// - [destructive] pinta o icone de vermelho (ex.: remover item).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.inverse = false,
    this.destructive = false,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool inverse;
  final bool destructive;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final base = destructive
        ? AppColors.errorText
        : inverse
        ? Colors.white
        : selected
        ? AppColors.primaryDark
        : AppColors.textGray;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 24),
      style: ButtonStyle(
        fixedSize: const WidgetStatePropertyAll(Size(48, 48)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? (inverse
                    ? Colors.white.withValues(alpha: 0.5)
                    : AppColors.disabledText)
              : base,
        ),
        backgroundColor: WidgetStatePropertyAll(
          selected && !inverse ? AppColors.primaryLight : Colors.transparent,
        ),
        overlayColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) {
            return base.withValues(alpha: 0.12);
          }
          if (s.contains(WidgetState.hovered)) {
            return base.withValues(alpha: 0.08);
          }
          if (s.contains(WidgetState.focused)) {
            return base.withValues(alpha: 0.12);
          }
          return Colors.transparent;
        }),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(color: base, width: 2)
              : BorderSide.none,
        ),
        splashFactory: NoSplash.splashFactory,
      ),
    );
  }
}
