import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/constants/app_assets.dart';
import '../core/constants/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../l10n/strings.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_button.dart';

/// Login da Nexora ERP.
///
/// Utilizador: funcionario/gestor de uma empresa cliente, com credenciais
/// criadas pelo administrador. Tarefa unica: entrar depressa e sem duvidas.
/// O ecra tem so marca, dois campos, uma accao principal e o feedback
/// necessario (validacao por campo, erro do servidor/offline, carregamento).
///
/// Botoes e campos herdam o estilo de [AppTheme]; aqui so ha layout.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Credenciais de teste so em debug; nunca chegam a um build de release.
  final _emailCtrl = TextEditingController(
    text: kDebugMode ? 'ana.machava@teste.com' : null,
  );
  final _passwordCtrl = TextEditingController(
    text: kDebugMode ? '1234567890' : null,
  );
  final _formKey = GlobalKey<FormState>();
  final _passwordFocus = FocusNode();

  bool _showForgotInfo = false;

  /// Erro devolvido pelo servidor (credenciais erradas, sem rede, ...).
  /// Mostrado no proprio formulario, nao num SnackBar que desaparece.
  String? _serverError;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      ),
    );
  }

  void _clearServerError() {
    if (_serverError != null) setState(() => _serverError = null);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          TextInput.finishAutofillContext();
          Navigator.pushReplacementNamed(context, '/home');
        } else if (state is AuthFailureState) {
          setState(() => _serverError = state.message);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenGutter,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.formMaxWidth,
                    ),
                    child: BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) =>
                          _buildForm(s, loading: state is AuthLoading),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AppStrings s, {required bool loading}) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.s32),

            // ── Marca ──────────────────────────────────────────────────
            // PNG quadrado com muita margem: o recorte mostra so a faixa
            // do icone + "Nexora ERP".
            Center(
              child: ClipRect(
                child: Align(
                  heightFactor: 0.3,
                  child: Image.asset(
                    AppAssets.nexoraLogo,
                    width: 160,
                    fit: BoxFit.contain,
                    semanticLabel: 'Nexora ERP',
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s40),

            // ── Cabecalho ──────────────────────────────────────────────
            Semantics(
              header: true,
              child: Text(
                s.loginWelcome,
                textAlign: TextAlign.center,
                style: AppTypography.headline,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              s.loginSubtitle,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.textGray),
            ),
            const SizedBox(height: AppSpacing.s32),

            // ── Erro do servidor / offline ─────────────────────────────
            if (_serverError != null) ...[
              AppInlineAlert(
                type: AppFeedbackType.error,
                message: _serverError!,
              ),
              const SizedBox(height: AppSpacing.s24),
            ],

            // ── E-mail ─────────────────────────────────────────────────
            AppTextField(
              label: s.authEmail,
              controller: _emailCtrl,
              type: AppFieldType.email,
              hint: s.loginEmailHint,
              enabled: !loading,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => _clearServerError(),
              onSubmitted: (_) => _passwordFocus.requestFocus(),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return s.loginEmailRequired;
                if (!_emailPattern.hasMatch(value)) return s.loginEmailInvalid;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.s16),

            // ── Palavra-passe ──────────────────────────────────────────
            // A recuperacao fica na linha da etiqueta do campo a que se
            // refere, em vez de um link solto no formulario.
            AppTextField(
              label: s.authPassword,
              controller: _passwordCtrl,
              focusNode: _passwordFocus,
              type: AppFieldType.password,
              hint: s.loginPasswordHint,
              enabled: !loading,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: (_) => _clearServerError(),
              onSubmitted: (_) => _submit(),
              validator: (v) =>
                  (v == null || v.isEmpty) ? s.loginPasswordRequired : null,
              labelTrailing: TextButton(
                onPressed: () =>
                    setState(() => _showForgotInfo = !_showForgotInfo),
                style: TextButton.styleFrom(
                  // Mantem 48px de largura de toque, mas a altura encolhe
                  // para nao afastar a etiqueta do campo.
                  minimumSize: const Size(AppSpacing.s48, AppSpacing.s24),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: AppTypography.label,
                ),
                child: Text(s.loginForgotShort),
              ),
            ),
            if (_showForgotInfo) ...[
              const SizedBox(height: AppSpacing.s16),
              AppInlineAlert(
                type: AppFeedbackType.info,
                message: s.loginForgotInfo,
              ),
            ],
            const SizedBox(height: AppSpacing.s32),

            // ── Accao principal ────────────────────────────────────────
            AppButton.primary(
              label: s.authLogin,
              onPressed: _submit,
              loading: loading,
              expand: true,
            ),
            const SizedBox(height: AppSpacing.s24),

            // Sem auto-registo: as contas sao criadas pelo administrador da
            // empresa. So se indica a quem pedir acesso.
            Text(
              s.loginNoAccessInfo,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.s24),
          ],
        ),
      ),
    );
  }
}
