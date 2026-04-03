import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/issues_provider.dart';
import '../../../core/models/issue.dart';

class IssuesScreen extends ConsumerWidget {
  const IssuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues = ref.watch(issuesProvider);
    final statuses = ref.watch(issueStatusesProvider);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text('Issues',
                    style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                // Status filter
                statuses.when(
                  data: (statusList) => DropdownButton<String>(
                    value: ref.watch(issuesFilterProvider)['status_id']?.toString(),
                    hint: const Text('Status'),
                    items: [
                      const DropdownMenuItem(
                          value: 'open', child: Text('Open')),
                      const DropdownMenuItem(
                          value: 'closed', child: Text('Closed')),
                      const DropdownMenuItem(value: '*', child: Text('All')),
                      ...statusList.map((s) => DropdownMenuItem(
                          value: s.id.toString(), child: Text(s.name))),
                    ],
                    onChanged: (value) {
                      final filters = {...ref.read(issuesFilterProvider)};
                      filters['status_id'] = value;
                      filters['offset'] = 0;
                      ref.read(issuesFilterProvider.notifier).state = filters;
                    },
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => context.go('/issues/new'),
                  icon: const Icon(Icons.add),
                  label: const Text('New Issue'),
                ),
              ],
            ),
          ),
          Expanded(
            child: issues.when(
              data: (issueList) => issueList.isEmpty
                  ? const Center(child: Text('이슈가 없습니다.'))
                  : ListView.builder(
                      itemCount: issueList.length,
                      itemBuilder: (context, index) =>
                          _IssueListItem(issue: issueList[index]),
                    ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueListItem extends StatelessWidget {
  final Issue issue;

  const _IssueListItem({required this.issue});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('#${issue.id} ${issue.subject}'),
        subtitle: Text(
          '${issue.project.name} | ${issue.tracker?.name ?? ""} | '
          '${issue.status?.name ?? ""} | ${issue.assignedTo?.name ?? "미배정"}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (issue.doneRatio != null)
              SizedBox(
                width: 60,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${issue.doneRatio}%',
                        style: Theme.of(context).textTheme.bodySmall),
                    LinearProgressIndicator(
                        value: issue.doneRatio! / 100.0),
                  ],
                ),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () => context.go('/issues/${issue.id}'),
      ),
    );
  }
}
