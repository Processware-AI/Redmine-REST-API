import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/issue.dart';

class IssueSummaryCard extends StatelessWidget {
  final Issue issue;

  const IssueSummaryCard({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: _priorityIcon(issue.priority?.name),
      title: Text(
        '#${issue.id} ${issue.subject}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${issue.project.name} | ${issue.status?.name ?? ""} | ${issue.assignedTo?.name ?? "미배정"}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: issue.doneRatio != null
          ? SizedBox(
              width: 50,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${issue.doneRatio}%',
                      style: Theme.of(context).textTheme.bodySmall),
                  LinearProgressIndicator(
                    value: issue.doneRatio! / 100.0,
                  ),
                ],
              ),
            )
          : null,
      onTap: () => context.go('/issues/${issue.id}'),
    );
  }

  Widget _priorityIcon(String? priority) {
    final color = switch (priority) {
      'Urgent' || 'Immediate' => Colors.red,
      'High' => Colors.orange,
      'Normal' => Colors.blue,
      'Low' => Colors.grey,
      _ => Colors.blue,
    };
    return Icon(Icons.flag, color: color, size: 20);
  }
}
