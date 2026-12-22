import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/inbox_service.dart';
import '../widgets/task_list.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'create_voice_task_screen.dart';
import 'main_shell.dart';
import 'notifications_screen.dart';
import 'task_search_screen.dart';
import 'tasks_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final _stream = InboxService.watchAll();
  List<InboxTask> _all = const [];
  String _count(bool Function(InboxTask) test) => '${_all.where(test).length}';

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'Good Morning';
    if (h >= 12 && h < 17) return 'Good Afternoon';
    if (h >= 17 && h < 21) return 'Good Evening';
    return 'Good Night';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.surface,
      body: Column(
        children: [
          EchoHeader(
            left: Row(
              spacing: 12,
              children: [
                Avatar(AuthService.displayName, size: 40),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rechecks every minute so greeting changes while open.
                    StreamBuilder<void>(
                      stream: Stream<void>.periodic(const Duration(minutes: 1)),
                      builder: (_, _) => Text(
                        '${_greeting()},',
                        style: T.bodySm.copyWith(color: C.onSurfaceVariant),
                      ),
                    ),
                    Text(AuthService.displayName, style: T.screenTitle),
                  ],
                ),
              ],
            ),
            right: Row(
              spacing: 8,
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
          ),
          Expanded(
            child: StreamBuilder<List<InboxTask>>(
              stream: _stream,
              builder: (context, snap) {
                _all = snap.data ?? const [];
                return PageBody(
                  bottom: 104,
                  spacing: 16,
                  children: [
                    if (snap.hasError) Text('Could not load: ${snap.error}'),
                    _pulse(context),
                    _shortcuts(),
                    SectionHeader(
                      'Priority Queue',
                      action: 'View All',
                      onAction: () => _openTasks(1),
                    ),
                    TaskList(
                      empty: 'No pending tasks',
                      limit: 3,
                      where: (t) => t.mine && t.status != 'Completed',
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openTasks(int tab) {
    tasksTab.value = tab;
    shellTab.value = 1;
  }

  Widget _pulse(BuildContext context) {
    final active = _all.where((t) => t.mine && t.status != 'Completed').length;
    return Box(
      color: C.primary,
      borderColor: null,
      radius: R.lg,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OPERATIONAL PULSE',
                      style: T.monoSm.copyWith(color: C.secondaryContainer),
                    ),
                    Text(
                      '$active Active Tasks',
                      style: T.headlineMd.copyWith(color: C.onPrimary),
                    ),
                  ],
                ),
              ),
              EchoButton(
                'Delegate',
                icon: Icons.mic,
                iconSize: 16,
                bg: C.accent,
                fg: C.onAccent,
                radius: R.full,
                style: T.labelSm,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                onTap: () => go(context, const CreateVoiceTaskScreen()),
              ),
            ],
          ),
          Row(
            spacing: 4,
            children: [
              _stat('Pending', _count((t) => t.mine && t.matches('Pending'))),
              _stat(
                'Active',
                _count((t) => t.mine && t.status == 'In Progress'),
              ),
              _stat('Overdue', _count((t) => t.mine && t.matches('Overdue'))),
              _stat('Done', _count((t) => t.mine && t.status == 'Completed')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: C.primaryContainer,
        borderRadius: BorderRadius.circular(R.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            child: Text(
              label,
              style: T.labelSm.copyWith(color: C.secondaryContainer),
            ),
          ),
          Text(value, style: T.titleLg.copyWith(color: C.onPrimary)),
        ],
      ),
    ),
  );

  Widget _shortcuts() => Row(
    spacing: 8,
    children: [
      Expanded(
        child: _shortcut(
          Icons.mark_email_unread_outlined,
          'Inbox',
          '${_count((t) => t.mine && t.unread)} unread',
          C.secondaryContainer,
          C.onSecondaryContainer,
          () => _openTasks(0),
        ),
      ),
      Expanded(
        child: _shortcut(
          Icons.route_outlined,
          'Chains',
          '${_count((t) => t.forwardedByMe && t.status != 'Completed')} active',
          C.infoContainer,
          C.onInfoContainer,
          () => _openTasks(3),
        ),
      ),
    ],
  );

  Widget _shortcut(
    IconData icon,
    String label,
    String sub,
    Color bg,
    Color fg,
    VoidCallback onTap,
  ) => Box(
    radius: R.lg,
    onTap: onTap,
    padding: const EdgeInsets.all(12),
    child: Row(
      spacing: 8,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(R.md),
          ),
          child: Icon(icon, size: 18, color: fg),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: T.titleMd),
              Text(sub, style: T.monoSm.copyWith(color: C.primary)),
            ],
          ),
        ),
      ],
    ),
  );
}