import 'package:material_ui/material_ui.dart';

import '../services/inbox_service.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/task_filters.dart';
import '../widgets/task_list.dart';
import 'inbox_screen.dart';
import 'my_tasks_screen.dart';
import 'notifications_screen.dart';
import 'sent_tasks_screen.dart';
import 'task_search_screen.dart';

/// Selected pill: 0 Inbox, 1 My Tasks, 2 Sent, 3 Chains.
final ValueNotifier<int> tasksTab = ValueNotifier<int>(0);

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final _stream = InboxService.watchAll();

  static const _tabs = [
    ('Inbox', Icons.mark_email_unread_outlined),
    ('My Tasks', Icons.task_outlined),
    ('Sent', Icons.send_outlined),
    ('Chains', Icons.route_outlined),
  ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: tasksTab,
    builder: (context, tab, _) => Column(
      children: [
        StreamBuilder<List<InboxTask>>(
          stream: _stream,
          builder: (context, snap) {
            final all = snap.data ?? const <InboxTask>[];
            final counts = [
              all.where((t) => t.mine && t.unread).length,
              all.where((t) => t.mine).length,
              all.where((t) => t.createdByMe).length,
              all.where((t) => t.forwardedByMe).length,
            ];
            return EchoHeader(
              divider: false,
              left: Text('Tasks', style: T.screenTitle),
              right: Row(
                spacing: 4,
                children: [
                  IconBox(
                    Icons.search,
                    onTap: () => go(context, const TaskSearchScreen()),
                  ),
                  IconBox(
                    Icons.notifications_outlined,
                    onTap: () => go(context, const NotificationsScreen()),
                  ),
                ],
              ),
              bottom: Padding(
                // Extra gap between the title row and the tabs.
                padding: const EdgeInsets.only(top: 10),
                // One fixed height, so tabs and filter button line up.
                child: SizedBox(
                  height: 40,
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 8,
                            children: [
                              for (var i = 0; i < _tabs.length; i++)
                                SizedBox(
                                  height: 40,
                                  child: _pill(i, tab == i, counts[i]),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (filtersFor(tab).isNotEmpty) FilterButton(tab: tab),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: IndexedStack(
              index: tab,
              children: [
                const InboxScreen(),
                const MyTasksScreen(),
                const SentTasksScreen(),
                PageBody(
                  bottom: 104,
                  children: [
                    TaskList(
                      empty: 'No delegation chains',
                      where: (t) => t.forwardedByMe,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pill(int i, bool on, int count) {
    final fg = on ? C.onPrimary : C.onSurfaceVariant;
    return Box(
      color: on ? C.primary : C.surfaceLowest,
      borderColor: on ? null : C.outlineVariant,
      radius: R.full,
      onTap: () => tasksTab.value = i,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        spacing: 6,
        children: [
          Icon(_tabs[i].$2, size: 16, color: fg),
          Text(_tabs[i].$1, style: T.labelMd.copyWith(color: fg)),
          Text('$count', style: T.monoSm.copyWith(color: fg)),
        ],
      ),
    );
  }
}