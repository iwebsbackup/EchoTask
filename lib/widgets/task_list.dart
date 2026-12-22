import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/task_details_screen.dart';
import '../services/inbox_service.dart';
import '../theme/tokens.dart';
import 'cards.dart';
import 'common.dart';

/// Live, filtered list of my tasks (used by My Tasks and Sent).
class TaskList extends StatefulWidget {
  const TaskList({
    super.key,
    required this.where,
    required this.empty,
    this.query = '',
    this.limit,
  });
  final int? limit;
  final String query;
  final bool Function(InboxTask) where;
  final String empty;
  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  late final _tasks = InboxService.watchAll();
  late final _people = FirebaseDatabase.instance.ref('Directory').onValue;

  @override
  Widget build(BuildContext context) => StreamBuilder<DatabaseEvent>(
    stream: _people,
    builder: (_, people) => StreamBuilder<List<InboxTask>>(
      stream: _tasks,
      builder: (context, snap) {
        if (snap.hasError) return EmptyNote('Could not load: ${snap.error}');
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        String who(String id) =>
            '${people.data?.snapshot.child('$id/username').value ?? '-'}';
        final list =
            snap.data!
                .where(widget.where)
                .where(
                  (t) =>
                      '${t.id} ${t.note} ${t.person} ${who(t.assigneeId)} ${who(t.initialId)}'
                          .toLowerCase()
                          .contains(widget.query),
                )
                .toList()
              ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        if (list.isEmpty) return EmptyNote(widget.empty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final t in list.take(widget.limit ?? list.length))
              Box(
                radius: R.lg,
                padding: const EdgeInsets.all(12),
                onTap: () => go(context, TaskDetailsScreen(taskId: t.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Avatar(t.avatar, size: 40),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.person, style: T.titleMd),
                              Text(
                                '${t.id} · ${t.stamp}',
                                style: T.monoSm.copyWith(
                                  color: C.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PriorityPill(t.priority),
                      ],
                    ),
                    Text(
                      'Sent to ${who(t.initialId)} · Now with ${who(t.assigneeId)}',
                      style: T.labelMd.copyWith(color: C.primary),
                    ),
                    if (t.note.isNotEmpty)
                      Text(
                        t.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: T.bodyMd,
                      ),
                    CardFooter(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusPill(t.status),
                          Flexible(
                            child: Text(
                              '${t.duration} · ${t.due}',
                              style: T.monoSm,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}
