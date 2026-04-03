import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/models/models.dart';
import '../providers/members_provider.dart';

class MembersScreen extends ConsumerWidget {
  final String projectId;

  const MembersScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberships = ref.watch(membershipsProvider(projectId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/projects/$projectId'),
                ),
                Text('멤버 관리',
                    style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () =>
                      _showAddMemberDialog(context, ref),
                  icon: const Icon(Icons.person_add),
                  label: const Text('멤버 추가'),
                ),
              ],
            ),
          ),
          Expanded(
            child: memberships.when(
              data: (list) => list.isEmpty
                  ? const Center(child: Text('멤버가 없습니다.'))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final member = list[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.person),
                            title: Text(member.memberName),
                            subtitle: Text(
                              member.roles.map((r) => r.name).join(', '),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () =>
                                  _deleteMember(context, ref, member),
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

  Future<void> _showAddMemberDialog(
      BuildContext context, WidgetRef ref) async {
    final users = await ref.read(usersProvider.future);
    final roles = await ref.read(rolesProvider.future);

    if (!context.mounted) return;

    int? selectedUserId;
    int? selectedRoleId;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('멤버 추가'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: '사용자'),
                items: users
                    .map((u) => DropdownMenuItem(
                        value: u.id, child: Text(u.fullName)))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedUserId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: '역할'),
                items: roles
                    .map((r) => DropdownMenuItem(
                        value: r.id, child: Text(r.name)))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedRoleId = v),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('취소')),
            FilledButton(
              onPressed: () async {
                if (selectedUserId != null && selectedRoleId != null) {
                  await ref
                      .read(redmineApiServiceProvider)
                      .createMembership(projectId, {
                    'user_id': selectedUserId,
                    'role_ids': [selectedRoleId],
                  });
                  ref.invalidate(membershipsProvider(projectId));
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('추가'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteMember(
      BuildContext context, WidgetRef ref, Membership member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('멤버 삭제'),
        content: Text('${member.memberName}을(를) 삭제하시겠습니까?'),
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
    if (confirmed == true) {
      await ref.read(redmineApiServiceProvider).deleteMembership(member.id);
      ref.invalidate(membershipsProvider(projectId));
    }
  }
}
