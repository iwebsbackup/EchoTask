import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/task_list.dart';

class TaskSearchScreen extends StatefulWidget {
  const TaskSearchScreen({super.key});
  @override
  State<TaskSearchScreen> createState() => _TaskSearchScreenState();
}

class _TaskSearchScreenState extends State<TaskSearchScreen> {
  static const _statuses = [
    'All',
    'Pending',
    'In Progress',
    'Completed',
    'Overdue',
  ];
  static const _priorities = [
    'Any priority',
    'Low',
    'Medium',
    'High',
    'Urgent',
  ];
  String _q = '', _status = 'All', _priority = 'Any priority';

  Widget _chips(List<String> items, String value, ValueChanged<String> set) =>
      ChipRow(
        children: [
          for (final f in items)
            FilterPill(
              f,
              selected: value == f,
              onTap: () => setState(() => set(f)),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.surface,
    body: Column(
      children: [
        EchoHeader(
          left: Row(
            spacing: 8,
            children: [
              const BackBox(),
              Expanded(
                child: SearchField(
                  hint: 'Task ID, employee, note keyword...',
                  onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageBody(
            bottom: 48,
            spacing: 12,
            children: [
              _chips(_statuses, _status, (v) => _status = v),
              _chips(_priorities, _priority, (v) => _priority = v),
              TaskList(
                empty: 'No matching tasks',
                query: _q,
                where: (t) =>
                    t.matches(_status) &&
                    (_priority == 'Any priority' || t.priority == _priority),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
