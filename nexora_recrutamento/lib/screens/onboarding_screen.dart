import 'package:flutter/material.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../l10n/strings.dart';
import '../widgets/app_button.dart';

/// Onboarding da Nexora ERP: 3 slides com foto real a ecra inteiro e o texto
/// por cima.
///
/// Decisoes:
/// - Um so caminho secundario ("Entrar", no topo) em vez de "Saltar" + link
///   "Ja tens conta?" — ambos iam para o mesmo sitio.
/// - Texto alinhado a esquerda: le-se melhor em blocos de varias linhas do
///   que centrado.
/// - Progresso em segmentos alinhados com o texto, que dizem tambem quantos
///   passos faltam.
/// - O gradiente escuro em baixo nao e decorativo: e o que garante contraste
///   do texto branco sobre qualquer foto.
/// - "Voltar" do Android recua um slide antes de sair.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  // Fotos reais da Unsplash (Unsplash License: uso comercial livre, sem
  // atribuicao obrigatoria), recortadas a 1440x2560:
  //  1. Ali Mkumbwa             — unsplash.com/photos/K-f_gTvdwTM
  //  2. Christina/wocintechchat — unsplash.com/photos/8jwCWlsBys8
  //  3. alex starnes            — unsplash.com/photos/PK_t0Lrh7MM
  static const _photos = [
    'assets/illustrations/onboarding_erp_1.jpg',
    'assets/illustrations/onboarding_erp_2.jpg',
    'assets/illustrations/onboarding_erp_3.jpg',
  ];

  static const _pageDuration = Duration(milliseconds: 300);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Evita o "piscar" da foto seguinte ao deslizar.
    for (final p in _photos) {
      precacheImage(AssetImage(p), context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(int count) {
    if (_page < count - 1) {
      _controller.nextPage(duration: _pageDuration, curve: Curves.easeOut);
    } else {
      _goLogin();
    }
  }

  void _goLogin() => Navigator.pushReplacementNamed(context, '/login');

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final slides = s.onbSlides;
    final isLast = _page == slides.length - 1;
    final slide = slides[_page];

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _controller.previousPage(
            duration: _pageDuration,
            curve: Curves.easeOut,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => Image.asset(
                _photos[i],
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),

            // Contraste: leve no topo (para "Entrar"), forte em baixo (texto).
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.18, 0.45, 0.78, 1.0],
                      colors: [
                        Color(0x66000000),
                        Color(0x00000000),
                        Color(0x00000000),
                        Color(0xB3000000),
                        Color(0xE6000000),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Topo: accao secundaria ─────────────────────────────────
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.s4,
                    right: AppSpacing.s8,
                  ),
                  child: AppButton.tertiary(
                    label: s.onbSignIn,
                    onPressed: _goLogin,
                    inverse: true,
                  ),
                ),
              ),
            ),

            // ── Baixo: conteudo do slide + accao principal ─────────────
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.readingMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenGutter,
                      0,
                      AppSpacing.screenGutter,
                      AppSpacing.s24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ProgressSegments(
                          count: slides.length,
                          current: _page,
                          label: '${_page + 1} / ${slides.length}',
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            slide.title,
                            style: AppTypography.display.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        Text(
                          slide.body,
                          style: AppTypography.bodyLarge.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s32),

                        AppButton.primary(
                          label: isLast ? s.onbGetStarted : s.onbNext,
                          onPressed: () => _next(slides.length),
                          expand: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Progresso em segmentos finos: o activo e os ja vistos a branco, os que
/// faltam translucidos; o contador "1 / 3" fica a direita para leitura rapida
/// e para leitores de ecra.
class _ProgressSegments extends StatelessWidget {
  final int count;
  final int current;
  final String label;

  const _ProgressSegments({
    required this.count,
    required this.current,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(count, (i) {
              final done = i <= current;
              return Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(
                    right: i == count - 1 ? 0 : AppSpacing.s8,
                  ),
                  decoration: BoxDecoration(
                    color: done
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: AppSpacing.s16),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
