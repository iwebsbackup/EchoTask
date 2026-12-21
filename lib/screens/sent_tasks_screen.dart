import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import '../widgets/task_list.dart';
import 'create_voice_task_screen.dart';

class SentTasksScreen extends StatefulWidget {
  const SentTasksScreen({super.key});
  @override
  State<SentTasksScreen> createState() => _SentTasksScreenState();
}

class _SentTasksScreenState extends State<SentTasksScreen> {
  static const _filters = [
    'All', 'New', 'Acknowledged', 'In Progress', 'Forwarded', 'Completed',
  ];
  String _filter = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.surface,
    body: Column(
      children: [
        EchoHeader(
          left: Text('Sent Tasks', style: T.headlineMd),
          right: EchoButton(
            'New',
            icon: Icons.mic,
            iconSize: 18,
            style: T.labelMd,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            onTap: () => go(context, const CreateVoiceTaskScreen()),
          ),
        ),
        Expanded(
          child: PageBody(
            bottom: 96,
            spacing: 12,
            children: [
              SearchField(
                hint: 'Search task ID or note...',
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
              ),
              ChipRow(
                children: [
                  for (final f in _filters)
                    FilterPill(
                      f,
                      selected: _filter == f,
                      onTap: () => setState(() => _filter = f),
                    ),
                ],
              ),
              TaskList(
                empty: 'No sent tasks',
                where: (t) =>
                    t.createdByMe &&
                    t.matches(_filter) &&
                    '${t.id} ${t.note}'.toLowerCase().contains(_query),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
