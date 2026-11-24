import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/constants/app_colors.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../l10n/strings.dart';
import '../widgets/nexora_logo.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../core/theme/app_typography.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _agreeToTerms = true;
  final _formKey = GlobalKey<FormState>();
  bool _termsError = false;

  /// Erro do servidor ao criar conta: fica visivel ate nova tentativa.
  String? _submitError;

  static final _emailPattern = RegExp(r'^[^@ ]+@[^@ ]+[.][^@ ]+$');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    // Todos os erros de validacao aparecem junto do campo respectivo.
    final fieldsOk = _formKey.currentState!.validate();
    setState(() {
      _termsError = !_agreeToTerms;
      _submitError = null;
    });
    if (!fieldsOk || !_agreeToTerms) return;

    final nome = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    context.read<AuthBloc>().add(
      AuthRegisterRequested(nome: nome, email: email, password: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.pushReplacementNamed(context, '/home');
        } else if (state is AuthFailureState) {
          setState(() => _submitError = state.message);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            const Positioned.fill(child: WaveBackground()),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 4),
                    child: AppIconButton(
                      icon: Icons.arrow_back,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 6),

                            // Horizontal logo (icon + text)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                NexoraLogoIcon(size: 38),
                                SizedBox(width: 10),
                                Text(
                                  'Nexora',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A2E2A),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            Text(
                              s.registerTitle,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A2E2A),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              s.registerSubtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 28),

                            AppTextField(
                              label: s.authName,
                              controller: _nameCtrl,
                              type: AppFieldType.name,
                              required: true,
                              validator: (v) => (v ?? '').trim().length < 2
                                  ? s.registerNameRequired
                                  : null,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              label: s.authEmail,
                              controller: _emailCtrl,
                              type: AppFieldType.email,
                              required: true,
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.isEmpty) return s.loginEmailRequired;
                                if (!_emailPattern.hasMatch(t)) {
                                  return s.loginEmailInvalid;
                                }
                                return null;
                              },
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              label: s.authPassword,
                              controller: _passwordCtrl,
                              type: AppFieldType.password,
                              required: true,
                              helper: s.registerPasswordMinLength,
                              validator: (v) => (v ?? '').length < 6
                                  ? s.registerPasswordMinLength
                                  : null,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              label: s.registerConfirmPasswordHint,
                              controller: _confirmPasswordCtrl,
                              type: AppFieldType.password,
                              required: true,
                              validator: (v) => v != _passwordCtrl.text
                                  ? s.registerPasswordsDoNotMatch
                                  : null,
                              textInputAction: TextInputAction.done,
                            ),
                            const SizedBox(height: 24),

                            // Terms checkbox
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _agreeToTerms,
                                    onChanged: (v) => setState(() {
                                      _agreeToTerms = v ?? false;
                                      if (_agreeToTerms) _termsError = false;
                                    }),
                                    activeColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      text: s.registerAgreeTerms,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: s.registerTermsAndConditions,
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_termsError) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  s.registerAcceptTerms,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.errorText,
                                  ),
                                ),
                              ),
                            ],
                            if (_submitError != null) ...[
                              const SizedBox(height: 16),
                              AppInlineAlert(
                                type: AppFeedbackType.error,
                                title: 'Conta não criada',
                                message: _submitError!,
                              ),
                            ],
                            const SizedBox(height: 24),

                            // Sign Up button
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final loading = state is AuthLoading;
                                return SizedBox(
                                  width: double.infinity,
                                  child: AppButton.primary(
                                    label: s.authRegister,
                                    loading: loading,
                                    expand: true,
                                    onPressed: () => _submit(context),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 26),

                            // OR divider
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Text(
                                    s.loginOrDivider,
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            // Login link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  s.authHaveAccount,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Text(
                                    s.authLogin,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
