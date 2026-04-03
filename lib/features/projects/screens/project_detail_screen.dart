import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/projects_provider.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailProvider(projectId));

    return Scaffold(
      body: projectAsync.when(
        data: (project) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go('/projects'),
                  ),
                  Expanded(
                    child: Text(
                      project.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.go('/projects/$projectId/members'),
                    icon: const Icon(Icons.people),
                    label: const Text('멤버 관리'),
                  ),
                ],
              ),
              const Divider(),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row('식별자', project.identifier),
                      if (project.description != null)
                        _row('설명', project.description!),
                      if (project.homepage != null)
                        _row('홈페이지', project.homepage!),
                      _row('생성일',
                          DateFormat('yyyy-MM-dd').format(project.createdOn)),
                      _row('수정일',
                          DateFormat('yyyy-MM-dd').format(project.updatedOn)),
                    ],
                  ),
                ),
              ),
              if (project.trackers != null &&
                  project.trackers!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('트래커',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Divider(),
                        Wrap(
                          spacing: 8,
                          children: project.trackers!
                              .map((t) => Chip(label: Text(t.name)))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (project.enabledModules != null &&
                  project.enabledModules!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('활성 모듈',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Divider(),
                        Wrap(
                          spacing: 8,
                          children: project.enabledModules!
                              .map((m) => Chip(label: Text(m.name)))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}
