import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/models/time_entry.dart';

class TimeEntrySummaryCard extends StatelessWidget {
  final TimeEntry timeEntry;

  const TimeEntrySummaryCard({super.key, required this.timeEntry});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.timer, size: 20),
      title: Text(
        '${timeEntry.hours}h - ${timeEntry.activity.name}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${timeEntry.project.name} | ${DateFormat('yyyy-MM-dd').format(timeEntry.spentOn)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: timeEntry.comments != null && timeEntry.comments!.isNotEmpty
          ? Tooltip(
              message: timeEntry.comments!,
              child: const Icon(Icons.comment, size: 16),
            )
          : null,
    );
  }
}
