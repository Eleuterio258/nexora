/// Sistema de espacamento de 8px da Nexora ERP.
///
/// Todos os espacos (margens, paddings, gaps) saem desta escala. O unico
/// meio-passo permitido e [s4], para pares muito proximos (etiqueta ->
/// campo, titulo -> subtitulo, icone -> texto).
///
/// Regra pratica:
/// - 4–8   dentro de um mesmo elemento (etiqueta e campo, icone e texto)
/// - 16    entre elementos do mesmo grupo (campo e campo)
/// - 24–32 entre grupos (cabecalho e formulario, formulario e accao)
/// - 40+   entre blocos independentes do ecra
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s64 = 64;

  /// Margem lateral dos ecras em telemovel.
  static const double screenGutter = s24;

  /// Altura minima de controlos tocaveis (campos, linhas clicaveis).
  static const double controlHeight = s48;

  /// Altura dos botoes — a mesma que a app ja usava (52px) nas accoes
  /// principais, para nao alterar a presenca visual dos ecras existentes.
  static const double buttonHeight = 52;

  /// Botoes pequenos dentro de listas/cartoes (alvo de toque fica em 48px).
  static const double buttonHeightSmall = 36;

  /// Largura maxima de formularios/conteudo de leitura em ecras largos.
  static const double formMaxWidth = 400;
  static const double readingMaxWidth = 480;
}

/// Raios de canto: pequenos e consistentes (nada de "pilulas" por defeito).
abstract final class AppRadius {
  /// Indicadores, badges, barras de progresso.
  static const double sm = 4;

  /// Botoes, campos, menus, snackbars, dialogos.
  static const double md = 8;
}
