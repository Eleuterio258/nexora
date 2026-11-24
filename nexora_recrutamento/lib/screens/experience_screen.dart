import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../features/experience/data/models/experience_model.dart';
import '../features/experience/presentation/bloc/experience_bloc.dart';
import '../l10n/strings.dart';
import '../widgets/nexora_logo.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';

class ExperienceScreen extends StatefulWidget {
  const ExperienceScreen({super.key});

  @override
  State<ExperienceScreen> createState() => _ExperienceScreenState();
}

class _ExperienceScreenState extends State<ExperienceScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ExperienceBloc>().add(const ExperiencesLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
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
          strings.experienceTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        actions: [
          AppIconButton(
            icon: Icons.add,
            tooltip: strings.experienceAdd,
            inverse: true,
            onPressed: () => _showAddSheet(context),
          ),
        ],
      ),
      body: BlocBuilder<ExperienceBloc, ExperienceState>(
        builder: (context, state) {
          if (state is ExperienceLoading) {
            return const AppSkeletonList();
          }

          final experiences = state is ExperiencesLoaded
              ? state.experiences
              : <ExperienceModel>[];

          if (experiences.isEmpty) {
            return AppStateView(
              kind: AppStateKind.empty,
              icon: Icons.work_outline,
              title: strings.experienceEmptyTitle,
              message: strings.experienceEmptySub,
              actionLabel: strings.experienceEmptyAdd,
              actionIcon: Icons.add,
              onAction: () => _showAddSheet(context),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: experiences.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _ExpCard(
              exp: experiences[i],
              onDelete: () => context.read<ExperienceBloc>().add(
                ExperienceDeleted(experiences[i].id),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAddSheet(BuildContext context) async {
    final experience = await Navigator.push<ExperienceModel>(
      context,
      MaterialPageRoute(builder: (_) => const _AddExpScreen()),
    );
    if (experience != null && context.mounted) {
      context.read<ExperienceBloc>().add(ExperienceCreated(experience));
    }
  }
}

class _ExpCard extends StatelessWidget {
  final ExperienceModel exp;
  final VoidCallback onDelete;

  const _ExpCard({required this.exp, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Dismissible(
      key: ValueKey(exp.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.delete_outline, color: Color(0xFFE53935)),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(8)),
          boxShadow: [
            BoxShadow(
              color: Color(0x07000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: kPrimary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        exp.empresa.isNotEmpty ? exp.empresa[0] : 'E',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                exp.cargo,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                  color: Color(0xFF1A2E2A),
                                ),
                              ),
                            ),
                            if (exp.actual)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F8F0),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  strings.experienceCurrent,
                                  style: const TextStyle(
                                    color: kPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          exp.empresa,
                          style: const TextStyle(
                            color: Color(0xFF4A5568),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (exp.local != null && exp.local!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      exp.local!,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${exp.dataInicio}${exp.dataFim != null ? ' — ${exp.dataFim}' : ''}',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
              if (exp.descricao != null && exp.descricao!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  exp.descricao!,
                  style: const TextStyle(
                    color: Color(0xFF4A5568),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AddExpScreen extends StatefulWidget {
  const _AddExpScreen();

  @override
  State<_AddExpScreen> createState() => _AddExpScreenState();
}

class _AddExpScreenState extends State<_AddExpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cargoCtrl = TextEditingController();
  final _empresaCtrl = TextEditingController();
  final _localCtrl = TextEditingController();
  final _dataInicioCtrl = TextEditingController();
  final _dataFimCtrl = TextEditingController();
  final _descricaoCtrl = TextEditingController();
  bool _actual = false;

  @override
  void dispose() {
    _cargoCtrl.dispose();
    _empresaCtrl.dispose();
    _localCtrl.dispose();
    _dataInicioCtrl.dispose();
    _dataFimCtrl.dispose();
    _descricaoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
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
          strings.experienceAdd,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SheetField(
                label: strings.experienceJobTitle,
                icon: Icons.work_outline,
                controller: _cargoCtrl,
                required: true,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Indica o cargo.' : null,
              ),
              const SizedBox(height: 12),
              _SheetField(
                label: strings.experienceCompany,
                icon: Icons.business_outlined,
                controller: _empresaCtrl,
                required: true,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Indica a empresa.' : null,
              ),
              const SizedBox(height: 12),
              _SheetField(
                label: strings.experienceLocation,
                icon: Icons.location_on_outlined,
                controller: _localCtrl,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SheetField(
                      label: strings.experienceStartDate,
                      icon: Icons.calendar_today_outlined,
                      controller: _dataInicioCtrl,
                      hint: 'YYYY-MM-DD',
                      required: true,
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? 'Indica a data.'
                          : _validateDate(v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SheetField(
                      label: strings.experienceEndDate,
                      icon: Icons.calendar_today_outlined,
                      controller: _dataFimCtrl,
                      hint: 'YYYY-MM-DD',
                      validator: (v) {
                        final base = _validateDate(v);
                        if (base != null) return base;
                        final ini = DateTime.tryParse(
                          _dataInicioCtrl.text.trim(),
                        );
                        final fim = DateTime.tryParse((v ?? '').trim());
                        if (ini != null && fim != null && fim.isBefore(ini)) {
                          return 'Anterior à data de início.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _actual,
                    onChanged: (v) => setState(() => _actual = v ?? false),
                    activeColor: kPrimary,
                  ),
                  Text(
                    strings.experienceCurrent,
                    style: const TextStyle(
                      color: Color(0xFF1A2E2A),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SheetField(
                label: strings.experienceDescription,
                icon: Icons.notes_outlined,
                controller: _descricaoCtrl,
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: AppButton.primary(
                  label: strings.experienceAdd,
                  onPressed: _save,
                  expand: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Data opcional no formato que o backend espera (AAAA-MM-DD).
  String? _validateDate(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return null;
    final ok =
        RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(text) &&
        DateTime.tryParse(text) != null;
    return ok ? null : 'Usa o formato AAAA-MM-DD.';
  }

  void _save() {
    // Erros aparecem junto de cada campo (nao num toast que desaparece).
    if (!_formKey.currentState!.validate()) return;
    final cargo = _cargoCtrl.text.trim();
    final empresa = _empresaCtrl.text.trim();
    final dataInicio = _dataInicioCtrl.text.trim();

    final dataFim = _dataFimCtrl.text.trim();
    final experience = ExperienceModel(
      id: 0,
      candidatoId: 0,
      cargo: cargo,
      empresa: empresa,
      local: _localCtrl.text.trim().isEmpty ? null : _localCtrl.text.trim(),
      dataInicio: dataInicio,
      dataFim: dataFim.isEmpty ? null : dataFim,
      actual: _actual,
      descricao: _descricaoCtrl.text.trim().isEmpty
          ? null
          : _descricaoCtrl.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    Navigator.pop(context, experience);
  }
}

class _SheetField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final int maxLines;
  final String? hint;

  const _SheetField({
    required this.label,
    required this.icon,
    required this.controller,
    this.maxLines = 1,
    this.hint,
    this.required = false,
    this.validator,
  });

  final bool required;
  final FormFieldValidator<String>? validator;

  // Delega no AppTextField (etiqueta fixa, 44px, estados). O [icon] deixou
  // de ser desenhado: icones so com funcao (regras de campos).
  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      controller: controller,
      hint: hint,
      required: required,
      validator: validator,
      type: maxLines > 1 ? AppFieldType.multiline : AppFieldType.text,
    );
  }
}
