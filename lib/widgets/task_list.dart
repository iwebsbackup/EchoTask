import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/task_details_screen.dart';
import '../services/inbox_service.dart';
import '../theme/tokens.dart';
import 'cards.dart';
import 'common.dart';

/// Live, filtered list of my tasks (used by My Tasks and Sent).
class TaskList extends StatefulWidget {
  const TaskList({super.key, required this.where, required this.empty, this.query = ''});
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
        final list = snap.data!
            .where(widget.where)
            .where(
              (t) => '${t.id} ${t.note} ${t.person} ${who(t.assigneeId)} ${who(t.initialId)}'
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
            for (final t in list)
              Box(
                padding: const EdgeInsets.all(16),
                onTap: () => go(context, TaskDetailsScreen(taskId: t.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${t.id} · ${t.duration}', style: T.monoSm),
                        PriorityPill(t.priority),
                      ],
                    ),
                    Text(
                      'Sent to ${who(t.initialId)} · Now with ${who(t.assigneeId)}',
                      style: T.titleMd,
                    ),
                    if (t.note.isNotEmpty)
                      Text(
                        t.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: T.bodySm.copyWith(color: C.onSurfaceVariant),
                      ),
                    CardFooter(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusPill(t.status),
                          Text(t.due, style: T.monoSm),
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
