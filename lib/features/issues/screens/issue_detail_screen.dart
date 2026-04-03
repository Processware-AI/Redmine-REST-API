import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/redmine_api_service.dart';
import '../providers/issues_provider.dart';

class IssueDetailScreen extends ConsumerWidget {
  final int issueId;

  const IssueDetailScreen({super.key, required this.issueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issueAsync = ref.watch(issueDetailProvider(issueId));

    return Scaffold(
      body: issueAsync.when(
        data: (issue) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go('/issues'),
                  ),
                  Expanded(
                    child: Text(
                      '#${issue.id} ${issue.subject}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => context.go('/issues/${issue.id}/edit'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteIssue(context, ref),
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
                      _detailRow('프로젝트', issue.project.name),
                      _detailRow('트래커', issue.tracker?.name ?? '-'),
                      _detailRow('상태', issue.status?.name ?? '-'),
                      _detailRow('우선순위', issue.priority?.name ?? '-'),
                      _detailRow('담당자', issue.assignedTo?.name ?? '미배정'),
                      _detailRow('작성자', issue.author?.name ?? '-'),
                      _detailRow('진행률', '${issue.doneRatio ?? 0}%'),
                      if (issue.startDate != null)
                        _detailRow('시작일',
                            DateFormat('yyyy-MM-dd').format(issue.startDate!)),
                      if (issue.dueDate != null)
                        _detailRow('완료일',
                            DateFormat('yyyy-MM-dd').format(issue.dueDate!)),
                      if (issue.estimatedHours != null)
                        _detailRow('예상 시간', '${issue.estimatedHours}h'),
                      if (issue.spentHours != null)
                        _detailRow('소요 시간', '${issue.spentHours}h'),
                    ],
                  ),
                ),
              ),
              if (issue.description != null &&
                  issue.description!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('설명',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Divider(),
                        SelectableText(issue.description!),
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

  Widget _detailRow(String label, String value) {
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
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _deleteIssue(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('이슈 삭제'),
        content: const Text('이 이슈를 삭제하시겠습니까?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('삭제')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(redmineApiServiceProvider).deleteIssue(issueId);
      ref.invalidate(issuesProvider);
      if (context.mounted) context.go('/issues');
    }
  }
}
