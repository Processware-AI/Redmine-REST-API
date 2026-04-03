import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/models.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/issue_summary_card.dart';
import '../widgets/time_entry_summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myIssues = ref.watch(myIssuesProvider);
    final recentIssues = ref.watch(recentIssuesProvider);
    final myTimeEntries = ref.watch(myTimeEntriesProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myIssuesProvider);
        ref.invalidate(recentIssuesProvider);
        ref.invalidate(myTimeEntriesProvider);
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 800) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            _buildMyIssuesSection(context, ref, myIssues),
                            const SizedBox(height: 16),
                            _buildRecentIssuesSection(
                                context, ref, recentIssues),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTimeEntriesSection(
                            context, ref, myTimeEntries),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildMyIssuesSection(context, ref, myIssues),
                    const SizedBox(height: 16),
                    _buildRecentIssuesSection(context, ref, recentIssues),
                    const SizedBox(height: 16),
                    _buildTimeEntriesSection(context, ref, myTimeEntries),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyIssuesSection(
      BuildContext context, WidgetRef ref, AsyncValue<List<Issue>> asyncValue) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('내 이슈',
                    style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () => context.go('/issues'),
                  child: const Text('전체 보기'),
                ),
              ],
            ),
            const Divider(),
            asyncValue.when<Widget>(
              data: (issues) => issues.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('할당된 이슈가 없습니다.'),
                    )
                  : Column(
                      children: [
                        for (final issue in issues)
                          IssueSummaryCard(issue: issue),
                      ],
                    ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentIssuesSection(
      BuildContext context, WidgetRef ref, AsyncValue<List<Issue>> asyncValue) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('최근 업데이트',
                style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            asyncValue.when<Widget>(
              data: (issues) => Column(
                children: [
                  for (final issue in issues)
                    IssueSummaryCard(issue: issue),
                ],
              ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeEntriesSection(
      BuildContext context, WidgetRef ref, AsyncValue<List<TimeEntry>> asyncValue) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('최근 작업 시간',
                    style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () => context.go('/time-entries'),
                  child: const Text('전체 보기'),
                ),
              ],
            ),
            const Divider(),
            asyncValue.when<Widget>(
              data: (entries) => entries.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('기록된 시간이 없습니다.'),
                    )
                  : Column(
                      children: [
                        for (final entry in entries)
                          TimeEntrySummaryCard(timeEntry: entry),
                      ],
                    ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }
}
