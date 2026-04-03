import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';

final projectsProvider = FutureProvider<List<Project>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getProjects(params: {'limit': 100});
  return (data['projects'] as List)
      .map((e) => Project.fromJson(e))
      .toList();
});

final projectDetailProvider =
    FutureProvider.family<Project, String>((ref, id) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getProject(id, params: {
    'include': 'trackers,issue_categories,enabled_modules',
  });
  return Project.fromJson(data['project']);
});
