import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';

final timeEntriesFilterProvider =
    StateProvider<Map<String, dynamic>>((ref) => {
          'sort': 'spent_on:desc',
          'limit': 25,
          'offset': 0,
        });

final timeEntriesProvider = FutureProvider<List<TimeEntry>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final filters = ref.watch(timeEntriesFilterProvider);
  final data = await api.getTimeEntries(params: filters);
  return (data['time_entries'] as List)
      .map((e) => TimeEntry.fromJson(e))
      .toList();
});

final timeEntryActivitiesProvider = FutureProvider<List<IdName>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getTimeEntryActivities();
  return (data['time_entry_activities'] as List)
      .map((e) => IdName.fromJson(e))
      .toList();
});
