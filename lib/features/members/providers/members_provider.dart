import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';

final membershipsProvider =
    FutureProvider.family<List<Membership>, String>((ref, projectId) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data =
      await api.getMemberships(projectId, params: {'limit': 100});
  return (data['memberships'] as List)
      .map((e) => Membership.fromJson(e))
      .toList();
});

final rolesProvider = FutureProvider<List<IdName>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getRoles();
  return (data['roles'] as List).map((e) => IdName.fromJson(e)).toList();
});

final usersProvider = FutureProvider<List<User>>((ref) async {
  final api = ref.watch(redmineApiServiceProvider);
  final data = await api.getUsers(params: {'limit': 100});
  return (data['users'] as List).map((e) => User.fromJson(e)).toList();
});
