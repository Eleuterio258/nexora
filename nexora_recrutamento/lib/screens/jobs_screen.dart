import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/jobs/domain/entities/job.dart';
import '../features/jobs/presentation/bloc/job_bloc.dart';
import '../widgets/nexora_logo.dart';
import 'job_details_screen.dart';
import 'notifications_screen.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_search_field.dart';

// JobBloc é fornecido globalmente em app.dart (MultiBlocProvider) — o
// carregamento inicial é despoletado em main_screen.dart.
class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _JobsView();
}

class _JobsView extends StatefulWidget {
  const _JobsView();

  @override
  State<_JobsView> createState() => _JobsViewState();
}

class _JobsViewState extends State<_JobsView> {
  String _selectedCategory = 'Todas';
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Job> _applyFilters(List<Job> jobs) {
    var filtered = jobs;
    if (_selectedCategory != 'Todas') {
      filtered = filtered
          .where((j) => j.category == _selectedCategory)
          .toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      filtered = filtered
          .where(
            (j) =>
                j.title.toLowerCase().contains(q) ||
                j.location.toLowerCase().contains(q),
          )
          .toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5EE),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nexora',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: kPrimary,
                        ),
                      ),
                      Text(
                        'Vagas',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    ),
                    child: Stack(
                      children: [
                        const Icon(
                          Icons.notifications_outlined,
                          size: 26,
                          color: Color(0xFF1A2E2A),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: kPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppSearchField(
                hint: 'Pesquisar vagas ou localização',
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            const SizedBox(height: 16),
            // Job list + category chips
            Expanded(
              child: BlocBuilder<JobBloc, JobState>(
                builder: (context, state) {
                  if (state is JobLoading || state is JobInitial) {
                    return const AppSkeletonList();
                  }
                  if (state is JobFailureState) {
                    return AppStateView.error(
                      message: state.message,
                      onAction: () {
                        final authState = context.read<AuthBloc>().state;
                        final tenantId = authState is AuthAuthenticated
                            ? authState.user.tenantId
                            : null;
                        context.read<JobBloc>().add(
                          JobsLoadRequested(tenantId: tenantId),
                        );
                      },
                    );
                  }
                  final jobs = state is JobsLoaded ? state.jobs : <Job>[];
                  final categories = <String>{
                    'Todas',
                    ...jobs.map((j) => j.category).where((c) => c.isNotEmpty),
                  }.toList();
                  final filtered = _applyFilters(jobs);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 38,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: categories.length,
                          itemBuilder: (context, i) {
                            final cat = categories[i];
                            final active = cat == _selectedCategory;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedCategory = cat),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active ? kPrimary : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: active
                                          ? kPrimary
                                          : const Color(0xFFDDDDDD),
                                    ),
                                  ),
                                  child: Text(
                                    cat,
                                    style: TextStyle(
                                      color: active
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                      fontWeight: active
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: filtered.isEmpty
                            ? (jobs.isEmpty
                                  ? AppStateView(
                                      kind: AppStateKind.empty,
                                      icon: Icons.work_outline,
                                      title: 'Nenhuma vaga encontrada',
                                      message:
                                          'Ainda não há vagas publicadas. Volte mais tarde.',
                                      actionLabel: 'Tentar novamente',
                                      actionIcon: Icons.refresh,
                                      onAction: () {
                                        final authState = context
                                            .read<AuthBloc>()
                                            .state;
                                        final tenantId =
                                            authState is AuthAuthenticated
                                            ? authState.user.tenantId
                                            : null;
                                        context.read<JobBloc>().add(
                                          JobsLoadRequested(tenantId: tenantId),
                                        );
                                      },
                                    )
                                  : const AppStateView(
                                      kind: AppStateKind.empty,
                                      icon: Icons.search_off,
                                      title: 'Sem resultados',
                                      message:
                                          'Nenhuma vaga corresponde ao filtro.',
                                    ))
                            : RefreshIndicator(
                                onRefresh: () async {
                                  context.read<JobBloc>().add(
                                    const JobRefreshRequested(),
                                  );
                                },
                                child: ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, i) => _JobCard(
                                    job: filtered[i],
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            JobDetailsScreen(job: filtered[i]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;
  const _JobCard({required this.job, required this.onTap});

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return 'agora';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              job.category.isNotEmpty ? job.category[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Color(0xFF1A2E2A),
                fontWeight: FontWeight.w800,
                fontSize: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF1A2E2A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    job.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF4A5568),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          job.location,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        job.type,
                        style: const TextStyle(
                          color: kPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _timeAgo(job.postedAt),
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 12,
                        ),
                      ),
                    ],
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
