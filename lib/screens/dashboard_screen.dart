import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/inbox_service.dart';
import '../widgets/task_list.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'create_voice_task_screen.dart';
import 'employee_directory_screen.dart';
import 'main_shell.dart';
import 'notifications_screen.dart';
import 'task_search_screen.dart';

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
                    Text(AuthService.displayName, style: T.titleMd),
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
                  bottom: 96,
                  children: [
                    if (snap.hasError) Text('Could not load: ${snap.error}'),
                    _quickActions(context),
                    _overview(context),
                    _pending(context),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Box(
          color: C.primary,
          borderColor: null,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          onTap: () => go(context, const CreateVoiceTaskScreen()),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: C.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: C.onPrimary.withValues(alpha: 0.2)),
                ),
                child: const Icon(Icons.mic, size: 24, color: C.onPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Voice Task',
                      style: T.labelLg.copyWith(color: C.onPrimary),
                    ),
                    Text(
                      'Record and assign a new task',
                      style: T.bodySm.copyWith(
                        color: C.onPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, size: 24, color: C.onPrimary),
            ],
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: _quickLink(
                Icons.inbox_outlined,
                'View Inbox',
                _count((t) => t.mine && t.unread) + ' new',
                C.tertiary,
                () => shellTab.value = 1,
              ),
            ),
            Expanded(
              child: _quickLink(
                Icons.task_alt,
                'View My Tasks',
                _count((t) => t.mine),
                C.onSurfaceVariant,
                () => shellTab.value = 3,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickLink(
    IconData icon,
    String label,
    String badge,
    Color badgeColor,
    VoidCallback onTap,
  ) {
    return Box(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              spacing: 8,
              children: [
                Icon(icon, size: 18, color: C.primary),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: T.labelMd,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Text(badge, style: T.monoSm.copyWith(color: badgeColor)),
        ],
      ),
    );
  }

  Widget _overview(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SectionHeader(
          'Task Overview',
          action: 'Directory',
          icon: Icons.group_outlined,
          onAction: () => go(context, const EmployeeDirectoryScreen()),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: StatCard('Total Tasks Received', _count((t) => t.mine || t.forwardedByMe), C.onSurface),
            ),
            Expanded(child: StatCard('Pending Tasks', _count((t) => t.mine && t.matches('Pending')), C.warning)),
          ],
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(child: StatCard('In Progress', _count((t) => t.mine && t.status == 'In Progress'), C.primary)),
            Expanded(child: StatCard('Completed Tasks', _count((t) => t.mine && t.status == 'Completed'), C.success)),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: C.surfaceLowest,
            borderRadius: BorderRadius.circular(R.md),
            border: Border.all(color: C.outlineVariant),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'Tasks Forwarded by You',
                    style: T.labelSm.copyWith(color: C.onSurfaceVariant),
                  ),
                  Text(
                    'Active in delegation chains',
                    style: T.bodySm.copyWith(color: C.onSurfaceVariant),
                  ),
                ],
              ),
              Text(_count((t) => t.forwardedByMe), style: T.headlineLg.copyWith(color: C.info)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pending(BuildContext context) => TaskList(
    empty: 'No pending tasks',
    where: (t) => t.mine && t.status != 'Completed',
  );
}
