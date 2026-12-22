import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import '../services/task_service.dart';
import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';

class ForwardTaskScreen extends StatefulWidget {
  const ForwardTaskScreen({super.key, required this.taskId});
  final String taskId;
  @override
  State<ForwardTaskScreen> createState() => _ForwardTaskScreenState();
}

class _ForwardTaskScreenState extends State<ForwardTaskScreen> {
  late final _people = TaskService.people();
  late final _task = FirebaseDatabase.instance
      .ref('Tasks/${widget.taskId}')
      .get();
  final _note = TextEditingController();
  final _player = AudioPlayer();
  Person? _next;
  String _query = '';
  bool _playing = false, _busy = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    _note.dispose();
    _player.dispose();
    super.dispose();
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _toggle(String url) async {
    try {
      _playing ? await _player.pause() : await _player.play(UrlSource(url));
      if (mounted) setState(() => _playing = !_playing);
    } catch (e) {
      if (mounted) _toast('Audio error: $e');
    }
  }

  Future<void> _forward() async {
    if (_busy) return;
    final to = _next;
    if (to == null) return _toast('Select an employee.');
    setState(() => _busy = true);
    try {
      await TaskService.forward(widget.taskId, to, _note.text.trim());
      if (!mounted) return;
      _toast('${widget.taskId} forwarded to ${to.name}');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      _toast('Forward failed: $e');
      setState(() => _busy = false);
    }
  }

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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.taskId,
                    style: T.monoSm.copyWith(color: C.onSurfaceVariant),
                  ),
                  Text('Forward Task', style: T.screenTitle),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Person>>(
            stream: _people,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }
              final list = (snap.data ?? const <Person>[])
                  .where((p) => p.name.contains(_query.toLowerCase()))
                  .toList();
              return PageBody(
                bottom: 48,
                children: [
                  FutureBuilder<DataSnapshot>(
                    future: _task,
                    builder: (_, task) => Box(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        spacing: 12,
                        children: [
                          PlayCircle(
                            size: 36,
                            icon: _playing ? Icons.pause : Icons.play_arrow,
                            iconSize: 20,
                            onTap: () {
                              final url = task.data
                                  ?.child('originalAudioPath')
                                  .value;
                              if (url != null) _toggle('$url');
                            },
                          ),
                          Expanded(
                            child: Text(
                              'Original Voice Note',
                              style: T.titleMd,
                            ),
                          ),
                          const Icon(
                            Icons.lock_outline,
                            size: 18,
                            color: C.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text('Forward To', style: T.titleMd),
                  SearchField(
                    hint: 'Search next employee...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  Column(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final p in list)
                        PersonRadioRow(
                          name: p.name,
                          subtitle: p.email,
                          avatar: p.name,
                          selected: _next?.uid == p.uid,
                          onTap: () => setState(() => _next = p),
                        ),
                    ],
                  ),
                  TextField(
                    controller: _note,
                    minLines: 3,
                    maxLines: 5,
                    style: T.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Add instructions for the next employee...',
                      filled: true,
                      fillColor: C.surfaceLowest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(R.sm),
                      ),
                    ),
                  ),
                  EchoButton(
                    _busy ? 'Forwarding...' : 'Forward Task',
                    icon: Icons.forward,
                    onTap: _forward,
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