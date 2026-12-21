import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../services/inbox_service.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'create_voice_task_screen.dart';
import 'task_details_screen.dart';
import 'task_search_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});
  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  static const _filters = [
    'All',
    'New',
    'Acknowledged',
    'In Progress',
    'Completed',
    'Forwarded',
  ];
  String _filter = 'All';
  late final Stream<List<InboxTask>> _stream = InboxService.watch();
  final _player = AudioPlayer();
  String? _playing;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = null);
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
      setState(() => _playing = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  Future<void> _play(InboxTask t) => _run(() async {
    if (_playing == t.id) {
      setState(() => _playing = null);
      return _player.pause();
    }
    setState(() => _playing = t.id);
    await _player.play(UrlSource(t.audioUrl));
    if (t.unread) await InboxService.markRead(t.id);
  });

  @override
  Widget build(BuildContext context) => StreamBuilder<List<InboxTask>>(
    stream: _stream,
    builder: _screen,
  );

  Widget _screen(BuildContext context, AsyncSnapshot<List<InboxTask>> snap) {
    final all = snap.data ?? const <InboxTask>[];
    final tasks = all
        .where((t) => _filter == 'All' || t.status == _filter)
        .toList();
    return Scaffold(
      backgroundColor: C.surface,
      body: Stack(
        children: [
          Column(
            children: [
              EchoHeader(
                left: Row(
                  spacing: 8,
                  children: [
                    Text('Inbox', style: T.headlineMd),
                    CountBadge('${all.length}'),
                  ],
                ),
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
                    if (snap.hasError)
                      EmptyNote('Could not load tasks: ${snap.error}')
                    else if (!snap.hasData)
                      const Center(child: CircularProgressIndicator())
                    else if (tasks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'No tasks here',
                            style: T.bodyMd.copyWith(color: C.onSurfaceVariant),
                          ),
                        ),
                      ),
                    Column(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final t in tasks)
                          _InboxCard(
                            t,
                            key: ValueKey(t.id),
                            playing: _playing == t.id,
                            onPlay: () => _play(t),
                            onOpen: () {
                              _player.stop();
                              setState(() => _playing = null);
                              _run(() => InboxService.markRead(t.id));
                              go(context, TaskDetailsScreen(taskId: t.id));
                            },
                            onAck: () =>
                                _run(() => InboxService.acknowledge(t.id)),
                          ),
                      ],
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
}

class _InboxCard extends StatelessWidget {
  const _InboxCard(
    this.t, {
    super.key,
    required this.playing,
    required this.onPlay,
    required this.onOpen,
    required this.onAck,
  });
  final InboxTask t;
  final bool playing;
  final VoidCallback onPlay, onOpen, onAck;

  @override
  Widget build(BuildContext context) {
    final unread = t.unread;
    return Box(
      color: unread ? C.surfaceLowest : C.surfaceLow,
      borderColor: unread ? C.primary : C.outlineVariant,
      borderWidth: unread ? 2 : 1,
      padding: const EdgeInsets.all(16),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                spacing: 8,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Avatar(t.avatar, size: 40),
                      if (unread)
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: C.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: C.surfaceLowest,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.person, style: T.titleMd),
                      Text(
                        '${t.id} · ${t.stamp}',
                        style: T.monoSm.copyWith(color: C.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
              PriorityPill(t.priority),
            ],
          ),
                      Box(
              color: unread ? C.surfaceLow : C.surfaceLowest,
              borderColor: unread ? null : C.outlineVariant,
              radius: R.sm,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  PlayCircle(
                    size: 32,
                    icon: playing ? Icons.pause : Icons.play_arrow,
                    onTap: onPlay,
                    bg: unread ? C.primary : C.secondaryContainer,
                    fg: unread ? C.onPrimary : C.onSecondaryContainer,
                  ),
                  Expanded(
                    child: Waveform(
                      count: 12,
                      active: unread ? 8 : 6,
                      activeColor: unread ? C.primary : C.outline,
                    ),
                  ),
                  Text(
                    t.duration,
                    style: T.monoSm.copyWith(
                      color: unread ? C.onSurface : C.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          Text(
            t.note,
            style: T.bodyMd.copyWith(
              color: unread ? C.onSurface : C.onSurfaceVariant,
            ),
          ),
          if (t.status == 'New')
            EchoButton('Acknowledge', icon: Icons.check, onTap: onAck),
          CardFooter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusPill(t.status),
                Text(
                  t.due,
                  style: T.monoSm.copyWith(
                    color: unread ? C.tertiary : C.onSurfaceVariant,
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
