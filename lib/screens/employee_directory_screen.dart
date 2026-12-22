import 'package:material_ui/material_ui.dart';

import '../services/task_service.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'create_voice_task_screen.dart';

class EmployeeDirectoryScreen extends StatefulWidget {
  const EmployeeDirectoryScreen({super.key});
  @override
  State<EmployeeDirectoryScreen> createState() =>
      _EmployeeDirectoryScreenState();
}

class _EmployeeDirectoryScreenState extends State<EmployeeDirectoryScreen> {
  String _q = '';
  late final _people = TaskService.people();

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<List<Person>>(stream: _people, builder: _screen);

  Widget _screen(BuildContext context, AsyncSnapshot<List<Person>> snap) {
    final directory = snap.data ?? const <Person>[];
    final list = directory
        .where(
          (e) =>
              '${e.name} ${e.email}'.toLowerCase().contains(_q.toLowerCase()),
        )
        .toList();
    return Scaffold(
      backgroundColor: C.surface,
      body: Column(
        children: [
          EchoHeader(
            left: Row(
              spacing: 8,
              children: [
                if (Navigator.of(context).canPop()) const BackBox(),
                Flexible(
                  child: Text(
                    'Team',
                    overflow: TextOverflow.ellipsis,
                    style: T.screenTitle,
                  ),
                ),
              ],
            ),
            right: Text(
              '${directory.length} Active',
              style: T.monoSm.copyWith(color: C.onSurfaceVariant),
            ),
            bottom: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                SearchField(
                  hint: 'Search employee name...',
                  onChanged: (v) => setState(() => _q = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageBody(
              bottom: 104,
              spacing: 12,
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No employees found',
                        style: T.bodyMd.copyWith(color: C.onSurfaceVariant),
                      ),
                    ),
                  ),
                for (final e in list)
                  Box(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      spacing: 12,
                      children: [
                        Avatar(e.name, size: 48),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.name, style: T.titleMd),
                              Text(
                                e.email,
                                style: T.bodySm.copyWith(
                                  color: C.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                'Active',
                                style: T.labelSm.copyWith(color: C.success),
                              ),
                            ],
                          ),
                        ),
                        PlayCircle(
                          size: 40,
                          icon: Icons.mic,
                          iconSize: 20,
                          onTap: () => go(
                            context,
                            CreateVoiceTaskScreen(initialRecipient: e.name),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}