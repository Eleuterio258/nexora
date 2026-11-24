import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../l10n/strings.dart';
import '../widgets/nexora_logo.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  final _locationCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  bool _isSaving = false;
  final _formKey = GlobalKey<FormState>();

  /// Erro ao guardar: fica visivel no topo do formulario ate nova tentativa
  /// (erro critico — nao pode desaparecer sozinho como um toast).
  String? _saveError;
  final _errorKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    _nameCtrl = TextEditingController(text: user?.nome ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.telefone ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _titleCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _saveError = null);
    if (!_formKey.currentState!.validate()) return;
    final nome = _nameCtrl.text.trim();

    context.read<AuthBloc>().add(
      AuthProfileUpdateRequested(nome: nome, telefone: _phoneCtrl.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() => _isSaving = true);
        } else {
          setState(() => _isSaving = false);
        }

        if (state is AuthProfileUpdateSuccess) {
          AppToast.success(context, 'Perfil actualizado.');
          Navigator.pop(context);
        } else if (state is AuthFailureState) {
          setState(() => _saveError = state.message);
          // O botao principal esta no fundo: leva o utilizador ate ao erro.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final ctx = _errorKey.currentContext;
            if (ctx != null) {
              Scrollable.ensureVisible(
                ctx,
                duration: const Duration(milliseconds: 200),
                alignment: 0.1,
              );
            }
          });
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFE8F5EE),
        appBar: AppBar(
          backgroundColor: kPrimary,
          elevation: 0,
          leading: AppIconButton(
            icon: Icons.arrow_back,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            inverse: true,
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            strings.personalInfoTitle,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          actions: [
            AppButton.tertiary(
              label: strings.personalInfoSave,
              inverse: true,
              loading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: const Color(0xFF9B7560),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 54,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: kPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    strings.personalInfoPhotoHint,
                    style: const TextStyle(
                      color: Color(0xFF9AA5B1),
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                if (_saveError != null) ...[
                  AppInlineAlert(
                    key: _errorKey,
                    type: AppFeedbackType.error,
                    title: 'Não foi possível guardar',
                    message: _saveError!,
                    actionLabel: 'Tentar novamente',
                    onAction: _isSaving ? null : _save,
                  ),
                  const SizedBox(height: 24),
                ],
                _SectionLabel(strings.personalInfoBasicDetails),
                const SizedBox(height: 12),
                _Field(
                  label: strings.personalInfoFullName,
                  controller: _nameCtrl,
                  icon: Icons.person_outline,
                  required: true,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Indica o nome.' : null,
                ),
                const SizedBox(height: 12),
                _Field(
                  label: strings.personalInfoJobTitle,
                  controller: _titleCtrl,
                  icon: Icons.work_outline,
                ),
                const SizedBox(height: 12),
                _Field(
                  label: strings.personalInfoLocation,
                  controller: _locationCtrl,
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 24),
                _SectionLabel(strings.personalInfoContact),
                const SizedBox(height: 12),
                _Field(
                  label: strings.personalInfoEmail,
                  controller: _emailCtrl,
                  icon: Icons.email_outlined,
                  keyboard: TextInputType.emailAddress,
                  readOnly: true,
                ),
                const SizedBox(height: 12),
                _Field(
                  label: strings.personalInfoPhone,
                  controller: _phoneCtrl,
                  icon: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                ),
                const SizedBox(height: 24),
                _SectionLabel(strings.personalInfoAbout),
                const SizedBox(height: 12),
                _Field(
                  label: strings.personalInfoBio,
                  controller: _bioCtrl,
                  icon: Icons.notes_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: AppButton.primary(
                    label: strings.personalInfoSaveChanges,
                    loading: _isSaving,
                    expand: true,
                    onPressed: _save,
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF9AA5B1),
        letterSpacing: 0.5,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboard;
  final int maxLines;
  final bool readOnly;

  const _Field({
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.maxLines = 1,
    this.readOnly = false,
    this.required = false,
    this.validator,
  });

  final bool required;
  final FormFieldValidator<String>? validator;

  AppFieldType get _type {
    if (maxLines > 1) return AppFieldType.multiline;
    if (keyboard == TextInputType.number) return AppFieldType.number;
    if (keyboard == TextInputType.phone) return AppFieldType.phone;
    if (keyboard == TextInputType.emailAddress) return AppFieldType.email;
    return AppFieldType.text;
  }

  // Delega no AppTextField (etiqueta fixa, 44px, estados, sem sombra).
  // O [icon] deixou de ser desenhado: icones so com funcao.
  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      controller: controller,
      readOnly: readOnly,
      required: required,
      validator: validator,
      type: _type,
    );
  }
}
