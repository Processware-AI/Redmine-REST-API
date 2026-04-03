import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/redmine_api_service.dart';
import '../providers/time_entries_provider.dart';

class TimeEntriesScreen extends ConsumerWidget {
  const TimeEntriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(timeEntriesProvider);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text('Time Entries',
                    style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => context.go('/time-entries/new'),
                  icon: const Icon(Icons.add),
                  label: const Text('New Entry'),
                ),
              ],
            ),
          ),
          Expanded(
            child: entries.when(
              data: (list) => list.isEmpty
                  ? const Center(child: Text('작업 시간 기록이 없습니다.'))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final entry = list[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.timer),
                            title: Text(
                              '${entry.hours}h - ${entry.activity.name}',
                            ),
                            subtitle: Text(
                              '${entry.project.name}'
                              '${entry.issue != null ? " | #${entry.issue!.id}" : ""}'
                              ' | ${DateFormat('yyyy-MM-dd').format(entry.spentOn)}'
                              ' | ${entry.user.name}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  context.go(
                                      '/time-entries/${entry.id}/edit');
                                } else if (value == 'delete') {
                                  final confirmed =
                                      await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('삭제'),
                                      content:
                                          const Text('이 기록을 삭제하시겠습니까?'),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text('취소')),
                                        FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text('삭제')),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await ref
                                        .read(redmineApiServiceProvider)
                                        .deleteTimeEntry(entry.id);
                                    ref.invalidate(timeEntriesProvider);
                                  }
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                    value: 'edit', child: Text('수정')),
                                const PopupMenuItem(
                                    value: 'delete', child: Text('삭제')),
                              ],
                            ),
                          ),
                        );
                      },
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
