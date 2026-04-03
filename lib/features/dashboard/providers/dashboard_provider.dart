import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';

final myIssuesProvider = FutureProvider<List<Issue>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getIssues(params: {
    'assigned_to_id': 'me',
    'status_id': 'open',
    'sort': 'priority:desc,updated_on:desc',
    'limit': 25,
  });
  final issues = (data['issues'] as List)
      .map((e) => Issue.fromJson(e))
      .toList();
  return issues;
});

final recentIssuesProvider = FutureProvider<List<Issue>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getIssues(params: {
    'sort': 'updated_on:desc',
    'limit': 10,
  });
  return (data['issues'] as List)
      .map((e) => Issue.fromJson(e))
      .toList();
});

final myTimeEntriesProvider = FutureProvider<List<TimeEntry>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getTimeEntries(params: {
    'user_id': 'me',
    'sort': 'spent_on:desc',
    'limit': 10,
  });
  return (data['time_entries'] as List)
      .map((e) => TimeEntry.fromJson(e))
      .toList();
});
