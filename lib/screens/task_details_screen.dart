import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import '../services/inbox_service.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'forward_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({super.key, required this.taskId});
  final String taskId;
  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  static const _speeds = [1.0, 1.25, 1.5, 2.0];
  final _db = FirebaseDatabase.instance;
  late final _task = _db.ref('Tasks/${widget.taskId}').onValue;
  late final _events = _db.ref('TaskEvents/${widget.taskId}').onValue;
  late final _people = _db.ref('Directory').onValue;
  final _player = AudioPlayer();
  bool _playing = false, _busy = false, _started = false;
  int _pos = 0, _speed = 0;

  @override
  void initState() {
    super.initState();
    _db
        .ref(
          'UserSettings/${FirebaseAuth.instance.currentUser!.uid}/defaultPlaybackSpeed',
        )
        .get()
        .then((s) {
          final i = _speeds.indexOf((s.value as num?)?.toDouble() ?? 1.0);
          if (mounted && i >= 0) setState(() => _speed = i);
        }, onError: (_) {});
    _player.onPositionChanged.listen((d) {
      if (mounted) setState(() => _pos = d.inSeconds);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _playing = _started = false;
          _pos = 0;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _toggle(String url) => _run(() async {
    if (_playing) {
      await _player.pause();
      if (mounted) setState(() => _playing = false);
      return;
    }
    _started ? await _player.resume() : await _player.play(UrlSource(url));
    await _player.setPlaybackRate(_speeds[_speed]);
    if (mounted) setState(() => _playing = _started = true);
  });

  Future<void> _setStatus(String status) async {
    if (_busy) return;
    setState(() => _busy = true);
    await _run(() => InboxService.setStatus(widget.taskId, status));
    if (mounted) setState(() => _busy = false);
  }

  String _clock(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  String _when(Object? ms) {
    if (ms is! int) return '-';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<DatabaseEvent>(
    stream: _people,
    builder: (_, people) => StreamBuilder<DatabaseEvent>(
      stream: _events,
      builder: (_, events) => StreamBuilder<DatabaseEvent>(
        stream: _task,
        builder: (_, task) {
          final data = task.data?.snapshot.value as Map?;
          final names = <String, String>{
            for (final c in people.data?.snapshot.children ?? <DataSnapshot>[])
              c.key!: '${c.child('username').value}',
          };
          final steps =
              [
                for (final c
                    in events.data?.snapshot.children ?? <DataSnapshot>[])
                  c.value as Map,
              ]..sort(
                (a, b) =>
                    (a['timestamp'] as int).compareTo(b['timestamp'] as int),
              );
          return _screen(data, names, steps, task.error ?? events.error);
        },
      ),
    ),
  );

  Widget _screen(
    Map? t,
    Map<String, String> names,
    List<Map> steps,
    Object? error,
  ) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    String who(Object? id) => id == uid ? 'You' : names[id] ?? '-';
    final status = '${t?['status'] ?? ''}';
    final mine = t?['currentAssigneeId'] == uid;
    final next = switch (status) {
      'New' || 'Forwarded' => ('Acknowledged', 'Acknowledge Task'),
      'Acknowledged' => ('In Progress', 'Mark In Progress'),
      'In Progress' => ('Completed', 'Mark Completed'),
      _ => null,
    };
    Widget kv(String k, String v) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(k, style: T.labelSm.copyWith(color: C.onSurfaceVariant)),
          Text(v, style: T.titleMd),
        ],
      ),
    );
    final total = (t?['originalAudioDuration'] as int?) ?? 0;
    final done = total == 0 ? 0.0 : (_pos / total).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: C.surface,
      body: Column(
        children: [
          EchoHeader(
            left: Row(
              spacing: 8,
              children: [
                const BackBox(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.taskId,
                      style: T.monoSm.copyWith(color: C.onSurfaceVariant),
                    ),
                    Text('Task Details', style: T.screenTitle),
                  ],
                ),
              ],
            ),
            right: t == null ? null : StatusPill(status),
          ),
          Expanded(
            child: t == null
                ? Center(
                    child: error == null
                        ? const CircularProgressIndicator()
                        : Text('Could not load task: $error'),
                  )
                : PageBody(
                    bottom: 48,
                    children: [
                      // Delegation chain: creator, then each recipient.
                      Box(
                        color: C.surfaceLow,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          [
                            who(t['originalCreatorId']),
                            for (final e in steps)
                              if (e['toEmployeeId'] != null)
                                who(e['toEmployeeId']),
                          ].join('  →  '),
                          style: T.labelSm,
                        ),
                      ),
                      Box(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                PriorityPill('${t['priority']}'),
                                Text(
                                  t['dueDate'] == null
                                      ? 'No due date'
                                      : 'Due ${_when(t['dueDate'])}',
                                  style: T.monoSm.copyWith(color: C.tertiary),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                kv(
                                  'Original Creator',
                                  who(t['originalCreatorId']),
                                ),
                                kv(
                                  'Current Assignee',
                                  who(t['currentAssigneeId']),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                kv('Created', _when(t['createdAt'])),
                                kv('Last Updated', _when(t['updatedAt'])),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Box(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            Text('Original Voice Note', style: T.titleMd),
                            Row(
                              spacing: 12,
                              children: [
                                PlayCircle(
                                  size: 44,
                                  icon: _playing
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                  iconSize: 24,
                                  onTap: () =>
                                      _toggle('${t['originalAudioPath']}'),
                                ),
                                Expanded(
                                  child: Waveform(
                                    fill: true,
                                    height: 28,
                                    active: (done * 30).round(),
                                  ),
                                ),
                              ],
                            ),
                            LinearProgressIndicator(
                              value: done,
                              minHeight: 6,
                              color: C.primary,
                              backgroundColor: C.surfaceHighest,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_clock(_pos)} / ${_clock(total)}',
                                  style: T.monoSm,
                                ),
                                Box(
                                  radius: R.sm,
                                  onTap: () {
                                    setState(
                                      () => _speed =
                                          (_speed + 1) % _speeds.length,
                                    );
                                    if (_playing) {
                                      _run(
                                        () => _player.setPlaybackRate(
                                          _speeds[_speed],
                                        ),
                                      );
                                    }
                                  },
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    '${_speeds[_speed]}x',
                                    style: T.monoSm,
                                  ),
                                ),
                              ],
                            ),
                            if ('${t['originalNote'] ?? ''}'.isNotEmpty)
                              Text('${t['originalNote']}', style: T.bodyMd),
                          ],
                        ),
                      ),
                      if (mine && next != null)
                        EchoButton(
                          _busy ? 'Saving...' : next.$2,
                          icon: Icons.check_circle_outline,
                          onTap: () => _setStatus(next.$1),
                        ),
                      if (mine && status != 'Completed')
                        EchoButton(
                          'Forward Task',
                          icon: Icons.forward,
                          onTap: () {
                            _player.pause();
                            setState(() => _playing = false);
                            go(
                              context,
                              ForwardTaskScreen(taskId: widget.taskId),
                            );
                          },
                        ),
                      Box(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            Text('History', style: T.titleMd),
                            for (final e in steps)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 4,
                                children: [
                                  Text(
                                    '${who(e['fromEmployeeId'])} · ${e['action']}'
                                    '${e['toEmployeeId'] == null ? '' : ' → ${who(e['toEmployeeId'])}'}',
                                    style: T.labelMd,
                                  ),
                                  Text(
                                    _when(e['timestamp']),
                                    style: T.monoSm.copyWith(
                                      color: C.onSurfaceVariant,
                                    ),
                                  ),
                                  if ('${e['additionalNote'] ?? ''}'.isNotEmpty)
                                    Text(
                                      '${e['additionalNote']}',
                                      style: T.bodySm,
                                    ),
                                ],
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