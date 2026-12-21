import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:material_ui/material_ui.dart';

import '../services/task_service.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';

enum _Rec { idle, recording, paused, recorded }

class CreateVoiceTaskScreen extends StatefulWidget {
  const CreateVoiceTaskScreen({super.key, this.initialRecipient});
  final String? initialRecipient;
  @override
  State<CreateVoiceTaskScreen> createState() => _CreateVoiceTaskScreenState();
}

class _CreateVoiceTaskScreenState extends State<CreateVoiceTaskScreen> {
  static const _priorities = ['Low', 'Medium', 'High', 'Urgent'];

  final _search = TextEditingController();
  final _note = TextEditingController();
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  late final Stream<List<Person>> _people = TaskService.people();

  Person? _recipient;
  String _query = '';
  String _priority = 'Medium';
  DateTime? _due;
  String? _path;
  _Rec _rec = _Rec.idle;
  int _seconds = 0;
  bool _playing = false;
  bool _paused = false;
  bool _sending = false;
  final List<double> _levels = List.filled(16, 6, growable: true);
  Timer? _tick;
  StreamSubscription<Amplitude>? _amp;
  StreamSubscription<void>? _done;

  @override
  void initState() {
    super.initState();
    _done = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = _paused = false);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _amp?.cancel();
    _done?.cancel();
    _recorder.dispose();
    _player.dispose();
    _search.dispose();
    _note.dispose();
    super.dispose();
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      _toast('Audio error: $e');
    }
  }

  void _startTick() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  Future<void> _toggleRecord() => _guard(() async {
    if (_sending) return;
    if (_rec == _Rec.recording || _rec == _Rec.paused) return _stop();
    if (!await _recorder.hasPermission()) {
      return _toast('Microphone permission denied. Enable it in Settings.');
    }
    await _player.stop();
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    _amp?.cancel();
    _amp = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 160))
        .listen((a) {
          if (!mounted || _rec != _Rec.recording) return;
          setState(() {
            _levels.removeAt(0);
            _levels.add(6 + ((a.current + 45).clamp(0, 45) / 45) * 30);
          });
        });
    if (!mounted) return;
    setState(() {
      _path = null;
      _seconds = 0;
      _playing = _paused = false;
      _rec = _Rec.recording;
    });
    _startTick();
  });

  Future<void> _pause() => _guard(() async {
    if (_rec != _Rec.recording) return;
    await _recorder.pause();
    _tick?.cancel();
    setState(() => _rec = _Rec.paused);
  });

  Future<void> _resume() => _guard(() async {
    if (_rec != _Rec.paused) return;
    await _recorder.resume();
    setState(() => _rec = _Rec.recording);
    _startTick();
  });

  Future<void> _stop() => _guard(() async {
    if (_rec != _Rec.recording && _rec != _Rec.paused) return;
    _tick?.cancel();
    _amp?.cancel();
    final path = await _recorder.stop();
    if (!mounted) return;
    setState(() {
      _path = path;
      _rec = path == null ? _Rec.idle : _Rec.recorded;
    });
  });

  Future<void> _reset() => _guard(() async {
    if (_sending) return;
    _tick?.cancel();
    _amp?.cancel();
    await _recorder.cancel();
    await _player.stop();
    final old = _path;
    if (old != null && await File(old).exists()) await File(old).delete();
    if (!mounted) return;
    setState(() {
      _path = null;
      _seconds = 0;
      _playing = _paused = false;
      _rec = _Rec.idle;
    });
  });

  Future<void> _togglePlayback() => _guard(() async {
    if (_path == null) return;
    if (_playing) {
      await _player.pause();
      setState(() {
        _playing = false;
        _paused = true;
      });
      return;
    }
    setState(() => _playing = true);
    _paused
        ? await _player.resume()
        : await _player.play(DeviceFileSource(_path!));
  });

  Future<void> _confirmLeave() async {
    if (_sending) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Discard recording?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? DateTime.now(),
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime(2030, 12, 31),
    );
    // Due = end of chosen day.
    if (d != null) {
      setState(() => _due = DateTime(d.year, d.month, d.day, 23, 59));
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    final to = _recipient;
    if (to == null) return _toast('Select a recipient.');
    _sending = true;
    await _stop();
    final path = _path;
    if (path == null || _seconds == 0) {
      _sending = false;
      return _toast('Record a voice note first.');
    }
    setState(() {});
    try {
      await _player.stop();
      final id = await TaskService.create(
        to: to,
        filePath: path,
        seconds: _seconds,
        note: _note.text.trim(),
        priority: _priority,
        due: _due,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('$id sent to ${to.name}')),
      );
    } catch (e) {
      _toast('Send failed: $e');
      if (mounted) setState(() => _sending = false);
    }
  }

  (String, Color, Color) get _pill {
    switch (_rec) {
      case _Rec.idle:
        return ('Ready to record', C.surfaceContainer, C.onSurfaceVariant);
      case _Rec.recording:
        return ('Recording', C.accent, C.onPrimary);
      case _Rec.paused:
        return ('Paused', C.warningContainer, C.onWarningContainer);
      case _Rec.recorded:
        return ('Recorded · Ready', C.tertiaryContainer, C.onTertiaryContainer);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Person>>(
      stream: _people,
      builder: (context, snap) => PopScope(
        // pop() from code bypasses canPop, so send still closes the screen.
        canPop: _rec == _Rec.idle && !_sending,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmLeave();
        },
        child: _screen(context, snap),
      ),
    );
  }

  Widget _screen(BuildContext context, AsyncSnapshot<List<Person>> snap) {
    final all = snap.data ?? const <Person>[];
    if (_recipient == null && widget.initialRecipient != null) {
      final want = widget.initialRecipient!.toLowerCase();
      for (final p in all) {
        if (p.name == want) _recipient = p;
      }
    }
    final list = all
        .where(
          (e) => '${e.name} ${e.email}'.toLowerCase().contains(
            _query.toLowerCase(),
          ),
        )
        .toList();
    final inset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: C.surface,
      body: Column(
        children: [
          EchoHeader(
            left: Row(
              spacing: 8,
              children: [
                const BackBox(),
                Flexible(
                  child: Text(
                    'Create Voice Task',
                    overflow: TextOverflow.ellipsis,
                    style: T.titleLg,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageBody(
              bottom: 48 + inset,
              children: [
                if (snap.hasError)
                  Text('Could not load employees: ${snap.error}')
                else if (!snap.hasData)
                  const Center(child: CircularProgressIndicator())
                else
                  _recipientSection(list),
                _recordingSection(),
                _detailsSection(),
                EchoButton(
                  _sending ? 'Sending...' : 'Send Voice Task',
                  icon: Icons.send,
                  onTap: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recipientSection(List<Person> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('1. Select Recipient', style: T.titleMd),
            Pill(
              _recipient?.name ?? 'None',
              bg: C.secondaryContainer,
              fg: C.onSecondaryContainer,
            ),
          ],
        ),
        SearchField(
          hint: 'Search employee by name...',
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
        ),
        Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (list.isEmpty)
              const EmptyNote('No employees. They appear after first login.'),
            for (final e in list)
              PersonRadioRow(
                name: e.name,
                subtitle: e.email,
                avatar: e.name,
                selected: _recipient?.uid == e.uid,
                onTap: () => setState(() => _recipient = e),
              ),
          ],
        ),
      ],
    );
  }

  Widget _recordingSection() {
    final pill = _pill;
    final isRec = _rec == _Rec.recording;
    final waveActive = _rec == _Rec.idle ? 0 : 999;
    final waveColor = isRec ? C.accent : C.primary;

    return Box(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 12,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('2. Voice Recording', style: T.titleMd),
              Pill(pill.$1, bg: pill.$2, fg: pill.$3),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: C.surfaceLow,
              borderRadius: BorderRadius.circular(R.md),
            ),
            child: Column(
              spacing: 12,
              children: [
                Text(_fmt(_seconds), style: T.displayLgMobile),
                Waveform(
                  fill: true,
                  center: true,
                  height: 40,
                  bars: List.of(_levels),
                  active: waveActive,
                  activeColor: waveColor,
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              PlayCircle(
                size: 44,
                bg: C.errorContainer,
                fg: C.onErrorContainer,
                icon: Icons.delete_outline,
                iconSize: 22,
                onTap: _reset,
              ),
              Material(
                color: C.accent,
                elevation: 3,
                shadowColor: Colors.black38,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _toggleRecord,
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(
                      isRec ? Icons.stop : Icons.mic,
                      size: 28,
                      color: C.onPrimary,
                    ),
                  ),
                ),
              ),
              PlayCircle(
                size: 44,
                bg: C.secondaryContainer,
                fg: C.onSecondaryContainer,
                icon: _playing ? Icons.pause : Icons.play_arrow,
                iconSize: 22,
                onTap: _togglePlayback,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              _smallBtn('Pause', _pause),
              _smallBtn('Resume', _resume),
              _smallBtn('Stop', _stop),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallBtn(String label, VoidCallback onTap) => Box(
    color: C.surfaceContainer,
    borderColor: null,
    radius: R.sm,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Text(label, style: T.labelSm.copyWith(color: C.onSurface)),
  );

  Widget _detailsSection() {
    final b = OutlineInputBorder(
      borderRadius: BorderRadius.circular(R.sm),
      borderSide: const BorderSide(color: C.outlineVariant),
    );
    return Box(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('3. Task Instructions & Priority', style: T.titleMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Additional Note', style: T.labelMd),
              TextField(
                controller: _note,
                minLines: 3,
                maxLines: 5,
                style: T.bodyMd,
                cursorColor: C.primary,
                decoration: InputDecoration(
                  hintText:
                      'Add context, checklists, or written instructions...',
                  hintStyle: T.bodyMd.copyWith(color: C.onSurfaceVariant),
                  filled: true,
                  fillColor: C.surfaceLowest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: b,
                  enabledBorder: b,
                  focusedBorder: b.copyWith(
                    borderSide: const BorderSide(color: C.primary, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Priority', style: T.labelMd),
              Row(
                spacing: 8,
                children: [
                  for (final p in _priorities)
                    Expanded(
                      child: Box(
                        color: _priority == p ? C.primary : C.surfaceLowest,
                        borderColor: _priority == p ? null : C.outlineVariant,
                        radius: R.full,
                        onTap: () => setState(() => _priority = p),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Center(
                          child: Text(
                            p,
                            maxLines: 1,
                            style: T.labelMd.copyWith(
                              color: _priority == p
                                  ? C.onPrimary
                                  : C.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text('Due Date (Optional)', style: T.labelMd),
              Box(
                radius: R.sm,
                onTap: _pickDate,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _due == null ? 'No due date' : _fmtDate(_due!),
                      style: T.bodyMd,
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: C.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
