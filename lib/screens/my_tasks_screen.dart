import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/task_list.dart';
import 'create_voice_task_screen.dart';
import 'task_search_screen.dart';

class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({super.key});
  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  static const _cats = ['Assigned to Me', 'Forwarded by Me', 'Created by Me'];
  static const _filters = ['All', 'Pending', 'In Progress', 'Completed', 'Overdue'];
  String _cat = _cats.first;
  String _filter = 'All';

  Widget _chips(List<String> items, String value, ValueChanged<String> set) =>
      ChipRow(
        children: [
          for (final f in items)
            FilterPill(f, selected: value == f, onTap: () => setState(() => set(f))),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.surface,
    body: Stack(
      children: [
        Column(
          children: [
            EchoHeader(
              left: Text('My Tasks', style: T.headlineMd),
              right: IconBox(
                Icons.search,
                onTap: () => go(context, const TaskSearchScreen()),
              ),
            ),
            Expanded(
              child: PageBody(
                bottom: 96,
                spacing: 16,
                children: [
                  _chips(_cats, _cat, (v) => _cat = v),
                  _chips(_filters, _filter, (v) => _filter = v),
                  TaskList(
                    empty: 'No tasks here',
                    where: (t) {
                      final inCat = _cat == _cats[0]
                          ? t.mine
                          : _cat == _cats[1]
                          ? t.forwardedByMe
                          : t.createdByMe;
                      return inCat && t.matches(_filter);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        MicFab(onTap: () => go(context, const CreateVoiceTaskScreen())),
      ],
    ),
  );
}
