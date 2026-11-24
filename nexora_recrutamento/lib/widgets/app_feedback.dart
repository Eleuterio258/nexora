import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_button.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  Sistema de feedback da Nexora ERP
//
//  Qual usar:
//  - AppToast         feedback temporario de uma accao que o utilizador fez
//                     ("Perfil actualizado."). Nunca para algo que exija accao.
//  - AppInlineAlert   contexto junto do conteudo (erro de envio de um
//                     formulario, aviso de dados em falta). Fica ate deixar de
//                     se aplicar => e a forma "persistente".
//  - AppBanner        estado do sistema que afecta o ecra todo (sem ligacao,
//                     sessao a expirar). Persistente, topo, largura total.
//  - AppConfirmDialog decisoes criticas/irreversiveis (eliminar, terminar
//                     sessao, descartar alteracoes). So para isso.
//  - AppLoadingView / AppSkeletonList / AppProgress  carregamento e progresso.
//  - AppStateView     ecra/lista vazio, erro com "Tentar novamente", pendente.
//
//  Regras: cor nunca sozinha (icone proprio + nome do tipo para leitores de
//  ecra); mensagens curtas e accionaveis; um toast de cada vez; sem pop-ups
//  para interaccoes normais.
// ═══════════════════════════════════════════════════════════════════════════

enum AppFeedbackType { success, error, warning, info }

extension AppFeedbackStyle on AppFeedbackType {
  /// Cor forte (>= 4.5:1 sobre branco): icone, contorno, titulo.
  Color get color => switch (this) {
    AppFeedbackType.success => AppColors.successStrong,
    AppFeedbackType.error => AppColors.errorText,
    AppFeedbackType.warning => AppColors.warningStrong,
    AppFeedbackType.info => AppColors.infoStrong,
  };

  /// Cor clara para o fundo escuro do toast.
  Color get onDarkColor => switch (this) {
    AppFeedbackType.success => AppColors.successOnDark,
    AppFeedbackType.error => AppColors.errorOnDark,
    AppFeedbackType.warning => AppColors.warningOnDark,
    AppFeedbackType.info => AppColors.infoOnDark,
  };

  /// Formas diferentes por tipo (nao so cor): visto, cruz, triangulo, "i".
  IconData get icon => switch (this) {
    AppFeedbackType.success => Icons.check_circle_outline,
    AppFeedbackType.error => Icons.error_outline,
    AppFeedbackType.warning => Icons.warning_amber_rounded,
    AppFeedbackType.info => Icons.info_outline,
  };

  /// Nome lido pelos leitores de ecra antes da mensagem.
  String get semanticName => switch (this) {
    AppFeedbackType.success => 'Sucesso',
    AppFeedbackType.error => 'Erro',
    AppFeedbackType.warning => 'Aviso',
    AppFeedbackType.info => 'Informação',
  };

  /// Erros e avisos ficam mais tempo: ha mais para ler e decidir.
  Duration get toastDuration => switch (this) {
    AppFeedbackType.success ||
    AppFeedbackType.info => const Duration(seconds: 3),
    AppFeedbackType.warning => const Duration(seconds: 5),
    AppFeedbackType.error => const Duration(seconds: 6),
  };
}

// ───────────────────────────────────────────────────────────────────────────
//  Toast (SnackBar)
// ───────────────────────────────────────────────────────────────────────────

/// Feedback temporario. Substitui o toast anterior (nunca empilha).
abstract final class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    AppFeedbackType type = AppFeedbackType.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: type.toastDuration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textDark,
          elevation: 0,
          margin: const EdgeInsets.all(AppSpacing.s16),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s16 - 4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          content: Semantics(
            liveRegion: true,
            label: '${type.semanticName}: $message',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(type.icon, size: 20, color: type.onDarkColor),
                const SizedBox(width: AppSpacing.s16 - 4),
                Expanded(
                  child: Text(
                    message,
                    style: AppTypography.body.copyWith(
                      color: AppColors.textLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: type.onDarkColor,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: AppFeedbackType.success);

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    message: message,
    type: AppFeedbackType.error,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void warning(BuildContext context, String message) =>
      show(context, message: message, type: AppFeedbackType.warning);

  static void info(BuildContext context, String message) =>
      show(context, message: message, type: AppFeedbackType.info);
}

// ───────────────────────────────────────────────────────────────────────────
//  Inline alert
// ───────────────────────────────────────────────────────────────────────────

/// Mensagem no fluxo do conteudo. Plana: fundo tingido + contorno fino +
/// icone + texto (sem barra lateral colorida).
/// Use [title] so quando a mensagem precisa de duas camadas (o que se passou
/// / o que fazer). [onDismiss] para alertas que o utilizador pode fechar.
class AppInlineAlert extends StatelessWidget {
  const AppInlineAlert({
    super.key,
    required this.type,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final AppFeedbackType type;
  final String message;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final color = type.color;
    return _EnterTransition(
      child: Semantics(
        liveRegion: true,
        container: true,
        label: type.semanticName,
        child: Container(
          // Sem barra lateral colorida (padrao generico de UI gerada): o tipo
          // le-se pelo icone, pelo fundo tingido e pelo contorno fino.
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s16 - 4,
            onDismiss == null ? AppSpacing.s16 : AppSpacing.s4,
            AppSpacing.s16 - 4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(type.icon, size: 20, color: color),
              const SizedBox(width: AppSpacing.s16 - 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null) ...[
                      Text(
                        title!,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                    ],
                    Text(
                      message,
                      style: AppTypography.body.copyWith(
                        color: title == null
                            ? AppColors.textDark
                            : AppColors.textGray,
                      ),
                    ),
                    if (actionLabel != null) ...[
                      const SizedBox(height: AppSpacing.s4),
                      Transform.translate(
                        offset: const Offset(-AppSpacing.s8, 0),
                        child: AppButton.tertiary(
                          label: actionLabel!,
                          size: AppButtonSize.small,
                          onPressed: onAction,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onDismiss != null)
                AppIconButton(
                  icon: Icons.close,
                  tooltip: 'Fechar',
                  onPressed: onDismiss,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
//  Banner de sistema
// ───────────────────────────────────────────────────────────────────────────

/// Aviso persistente a largura total, no topo do ecra, para estados do
/// SISTEMA que afectam todo o ecra (sem ligacao, sessao a expirar,
/// manutencao agendada) — nao para resultado de accoes (isso e toast/inline).
/// Fica ate a condicao desaparecer ou o utilizador o fechar.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.type,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final AppFeedbackType type;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final color = type.color;
    return _EnterTransition(
      child: Semantics(
        liveRegion: true,
        container: true,
        label: type.semanticName,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            border: Border(
              bottom: BorderSide(color: color.withValues(alpha: 0.4)),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            onDismiss == null ? AppSpacing.s16 : AppSpacing.s4,
            AppSpacing.s8,
          ),
          child: Row(
            children: [
              Icon(type.icon, size: 20, color: color),
              const SizedBox(width: AppSpacing.s16 - 4),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.body.copyWith(color: AppColors.textDark),
                ),
              ),
              if (actionLabel != null)
                AppButton.tertiary(
                  label: actionLabel!,
                  size: AppButtonSize.small,
                  onPressed: onAction,
                ),
              if (onDismiss != null)
                AppIconButton(
                  icon: Icons.close,
                  tooltip: 'Fechar',
                  onPressed: onDismiss,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Entrada subtil (150ms, fade + 4px de deslize) para mensagens que surgem
/// no meio do conteudo — evita o "salto" seco sem chamar a atencao em
/// excesso. Desligada quando o sistema pede menos animacoes.
class _EnterTransition extends StatelessWidget {
  const _EnterTransition({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * -4),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
//  Confirmacao
// ───────────────────────────────────────────────────────────────────────────

/// Dialogo para decisoes criticas. Devolve `true` so se o utilizador
/// confirmar (tocar fora ou "voltar" = cancelar).
///
/// O botao de confirmacao diz a accao ("Eliminar", "Terminar sessao"),
/// nunca "OK"/"Sim", para a decisao ser clara sem ler o texto todo.
abstract final class AppConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancelar',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSpacing.s24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s24,
              AppSpacing.s24,
              AppSpacing.s16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (destructive) ...[
                      Icon(
                        AppFeedbackType.warning.icon,
                        color: AppColors.errorText,
                        size: 24,
                        semanticLabel: AppFeedbackType.warning.semanticName,
                      ),
                      const SizedBox(width: AppSpacing.s16 - 4),
                    ],
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(title, style: AppTypography.title),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16 - 4),
                Text(
                  message,
                  style: AppTypography.body.copyWith(color: AppColors.textGray),
                ),
                const SizedBox(height: AppSpacing.s24),
                // Ordem da plataforma: cancelar a esquerda, accao a direita.
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    AppButton.tertiary(
                      label: cancelLabel,
                      onPressed: () => Navigator.pop(dialogContext, false),
                    ),
                    destructive
                        ? AppButton.destructive(
                            label: confirmLabel,
                            onPressed: () => Navigator.pop(dialogContext, true),
                          )
                        : AppButton.primary(
                            label: confirmLabel,
                            onPressed: () => Navigator.pop(dialogContext, true),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return result ?? false;
  }
}

// ───────────────────────────────────────────────────────────────────────────
//  Carregamento e progresso
// ───────────────────────────────────────────────────────────────────────────

/// Carregamento de um ecra/bloco sem estrutura conhecida (ou acao curta).
/// Para listas, preferir [AppSkeletonList], que mostra a forma do conteudo.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.label});

  /// Ex.: "A carregar vagas…" — opcional, util quando pode demorar.
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        label: label ?? 'A carregar',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primaryDark,
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(label!, style: AppTypography.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Esqueleto de lista: blocos cinza com a forma das linhas reais. Uma
/// pulsacao lenta e discreta indica actividade; desliga-se quando o sistema
/// pede menos animacoes.
class AppSkeletonList extends StatefulWidget {
  const AppSkeletonList({
    super.key,
    this.itemCount = 6,
    this.withAvatar = true,
  });

  final int itemCount;
  final bool withAvatar;

  @override
  State<AppSkeletonList> createState() => _AppSkeletonListState();
}

class _AppSkeletonListState extends State<AppSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.stop();
      _ctrl.value = 1;
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );

    return Semantics(
      label: 'A carregar',
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween(begin: 0.55, end: 1.0).animate(_ctrl),
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            // shrinkWrap: seguro dentro de qualquer pai (com ou sem scroll).
            shrinkWrap: true,
            padding: const EdgeInsets.all(AppSpacing.s24),
            itemCount: widget.itemCount,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s24),
            itemBuilder: (_, i) => Row(
              children: [
                if (widget.withAvatar) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(i.isEven ? 0.7 : 0.55, 14),
                      const SizedBox(height: AppSpacing.s8),
                      bar(i.isEven ? 0.45 : 0.6, 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Progresso determinado (upload/download/processamento por passos).
/// Mostra percentagem em texto — nao depender so da barra.
class AppProgress extends StatelessWidget {
  const AppProgress({super.key, required this.label, required this.value});

  final String label;

  /// 0.0–1.0
  final double value;

  @override
  Widget build(BuildContext context) {
    final pct = (value.clamp(0.0, 1.0) * 100).round();
    return Semantics(
      label: label,
      value: '$pct%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: AppTypography.bodySmall)),
              Text(
                '$pct%',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textDark,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 6,
              color: AppColors.primaryDark,
              backgroundColor: AppColors.surfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
//  Estados de ecra: vazio / erro / pendente
// ───────────────────────────────────────────────────────────────────────────

enum AppStateKind { empty, error, pending }

/// Estado de um ecra ou lista quando nao ha conteudo para mostrar.
/// - empty:   explica o vazio e oferece a primeira accao ("Adicionar").
/// - error:   o que falhou, em linguagem simples, + "Tentar novamente".
/// - pending: algo em curso do lado do servidor (ex.: em analise).
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  const AppStateView.error({
    super.key,
    this.title = 'Não foi possível carregar',
    required this.message,
    this.actionLabel = 'Tentar novamente',
    this.onAction,
  }) : kind = AppStateKind.error,
       icon = null,
       actionIcon = Icons.refresh;

  final AppStateKind kind;
  final String title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (IconData defaultIcon, Color iconColor) = switch (kind) {
      AppStateKind.empty => (Icons.inbox_outlined, AppColors.textMuted),
      AppStateKind.error => (AppFeedbackType.error.icon, AppColors.errorText),
      AppStateKind.pending => (Icons.schedule, AppColors.warningStrong),
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Semantics(
            liveRegion: kind == AppStateKind.error,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon ?? defaultIcon,
                  size: 40,
                  color: iconColor,
                  semanticLabel: kind == AppStateKind.error ? 'Erro' : null,
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.title,
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(
                      color: AppColors.textGray,
                    ),
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.s24),
                  kind == AppStateKind.error
                      ? AppButton.secondary(
                          label: actionLabel!,
                          icon: actionIcon,
                          onPressed: onAction,
                        )
                      : AppButton.primary(
                          label: actionLabel!,
                          icon: actionIcon,
                          onPressed: onAction,
                        ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
