import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';

final issuesFilterProvider = StateProvider<Map<String, dynamic>>((ref) => {
      'status_id': 'open',
      'sort': 'updated_on:desc',
      'limit': 25,
      'offset': 0,
    });

final issuesProvider = FutureProvider<List<Issue>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final filters = ref.watch(issuesFilterProvider);
  final data = await api.getIssues(params: filters);
  return (data['issues'] as List).map((e) => Issue.fromJson(e)).toList();
});

final issuesTotalCountProvider = FutureProvider<int>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final filters = ref.watch(issuesFilterProvider);
  final data = await api.getIssues(params: {...filters, 'limit': 1});
  return data['total_count'] as int;
});

final issueDetailProvider =
    FutureProvider.family<Issue, int>((ref, id) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getIssue(id, params: {'include': 'journals'});
  return Issue.fromJson(data['issue']);
});

final issueStatusesProvider = FutureProvider<List<IdName>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getIssueStatuses();
  return (data['issue_statuses'] as List)
      .map((e) => IdName.fromJson(e))
      .toList();
});

final trackersProvider = FutureProvider<List<IdName>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getTrackers();
  return (data['trackers'] as List).map((e) => IdName.fromJson(e)).toList();
});

final prioritiesProvider = FutureProvider<List<IdName>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getIssuePriorities();
  return (data['issue_priorities'] as List)
      .map((e) => IdName.fromJson(e))
      .toList();
});
