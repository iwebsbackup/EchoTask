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

  static const _lastStep = 2; // 0 record, 1 details, 2 employees

  int _step = 0;
  final Map<String, Person> _selected = {};
  bool _preselected = false;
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
  StreamSubscription<Duration>? _posSub;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted && (_playing || _paused)) setState(() => _position = p);
    });
    _done = _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _playing = _paused = false;
        _position = Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _posSub?.cancel();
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
    if (_rec == _Rec.recording) return _pause();
    if (_rec == _Rec.paused) return _resume();
    if (!await _recorder.hasPermission()) {
      return _toast('Microphone permission denied. Enable it in Settings.');
    }
    await _player.stop();
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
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
      _position = Duration.zero;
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
      _position = Duration.zero;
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

  Future<void> _next() async {
    if (_step == 0) {
      await _stop();
      if (_path == null || _seconds == 0) {
        return _toast('Record a voice note first.');
      }
      await _guard(() => _player.stop());
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _playing = _paused = false;
      _position = Duration.zero;
      _step++;
    });
  }

  void _back() {
    FocusScope.of(context).unfocus();
    setState(() => _step--);
  }

  /// One task per employee, so each has their own status and history.
  Future<void> _send() async {
    if (_sending) return;
    final path = _path;
    if (path == null || _seconds == 0)
      return _toast('Record a voice note first.');
    if (_selected.isEmpty) return _toast('Select at least one employee.');
    setState(() => _sending = true);
    final sent = <String>[];
    try {
      for (final to in _selected.values.toList()) {
        await TaskService.create(
          to: to,
          filePath: path,
          seconds: _seconds,
          note: _note.text.trim(),
          priority: _priority,
          due: _due,
        );
        sent.add(to.name);
        // Removed once sent, so a retry never sends duplicates.
        _selected.remove(to.uid);
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Task sent to ${sent.join(', ')}')),
      );
    } catch (e) {
      _toast(
        sent.isEmpty
            ? 'Send failed: $e'
            : 'Sent to ${sent.join(', ')}. Rest failed: $e',
      );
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
        canPop: _step == 0 && _rec == _Rec.idle && !_sending,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || _sending) return;
          _step > 0 ? _back() : _confirmLeave();
        },
        child: _screen(context, snap),
      ),
    );
  }

  Widget _screen(BuildContext context, AsyncSnapshot<List<Person>> snap) {
    final all = snap.data ?? const <Person>[];
    if (!_preselected && widget.initialRecipient != null) {
      final want = widget.initialRecipient!.toLowerCase();
      for (final p in all) {
        if (p.name.toLowerCase() == want) {
          _selected[p.uid] = p;
          _preselected = true;
        }
      }
    }
    final list = all
        .where(
          (e) => '${e.name} ${e.email}'.toLowerCase().contains(
            _query.toLowerCase(),
          ),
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
                const BackBox(),
                Flexible(
                  child: Text(
                    'Create Voice Task',
                    overflow: TextOverflow.ellipsis,
                    style: T.screenTitle,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageBody(
              key: ValueKey(_step),
              children: [
                if (_step == 0) _recordingSection(),
                if (_step == 0 && _rec == _Rec.recorded) _reviewSection(),
                if (_step == 1) _detailsSection(),
                if (_step == 2)
                  if (snap.hasError)
                    Text('Could not load employees: ${snap.error}')
                  else if (!snap.hasData)
                    const Center(child: CircularProgressIndicator())
                  else
                    _recipientSection(list),
              ],
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    final last = _step == _lastStep;
    final count = _selected.length;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: EchoButton(
                !last
                    ? 'Next'
                    : _sending
                    ? 'Sending...'
                    : count > 1
                    ? 'Send to $count Employees'
                    : 'Send Voice Task',
                icon: last ? Icons.send : Icons.arrow_forward,
                onTap: last ? _send : _next,
              ),
            ),
          ],
        ),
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
            Text('Select Employees', style: T.titleMd),
            Pill(
              '${_selected.length} selected',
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
            if (list.isEmpty) const EmptyNote('No employees found.'),
            for (final e in list) _personRow(e),
          ],
        ),
      ],
    );
  }

  Widget _personRow(Person e) {
    final on = _selected.containsKey(e.uid);
    return Semantics(
      checked: on,
      child: Box(
        radius: R.lg,
        borderColor: on ? C.primary : C.outlineVariant,
        borderWidth: on ? 2 : 1,
        padding: const EdgeInsets.all(12),
        onTap: () {
          if (_sending) return;
          setState(() {
            on ? _selected.remove(e.uid) : _selected[e.uid] = e;
          });
        },
        child: Row(
          spacing: 12,
          children: [
            Avatar(e.name, size: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name, style: T.titleMd),
                  Text(
                    e.email,
                    style: T.bodySm.copyWith(color: C.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(
              on ? Icons.check_box : Icons.check_box_outline_blank,
              color: on ? C.primary : C.outline,
            ),
          ],
        ),
      ),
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
              Text('Voice Recording', style: T.titleMd),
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
          _controls(),
        ],
      ),
    );
  }

  /// Left: delete. Center: start / pause / resume. Right: stop.
  Widget _controls() {
    final live = _rec == _Rec.recording || _rec == _Rec.paused;
    final done = _rec == _Rec.recorded;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _control(
          label: 'Delete',
          icon: Icons.delete_outline,
          bg: C.errorContainer,
          fg: C.onErrorContainer,
          onTap: live || done ? _reset : null,
        ),
        _control(
          label: switch (_rec) {
            _Rec.idle => 'Start',
            _Rec.recording => 'Pause',
            _Rec.paused => 'Resume',
            _Rec.recorded => 'Re-record',
          },
          icon: _rec == _Rec.recording ? Icons.pause : Icons.mic,
          bg: C.accent,
          fg: C.onPrimary,
          size: 80,
          onTap: _toggleRecord,
        ),
        _control(
          label: 'Stop',
          icon: Icons.stop,
          bg: C.secondaryContainer,
          fg: C.onSecondaryContainer,
          onTap: live ? _stop : null,
        ),
      ],
    );
  }

  Widget _control({
    required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    required VoidCallback? onTap,
    double size = 60,
  }) => Expanded(
    child: Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Column(
        spacing: 8,
        children: [
          // Same height for all, so circles and labels line up.
          SizedBox(
            height: 80,
            child: Center(
              child: PlayCircle(
                size: size,
                bg: bg,
                fg: fg,
                icon: icon,
                iconSize: size * 0.45,
                onTap: onTap,
              ),
            ),
          ),
          Text(label, style: T.labelLg),
        ],
      ),
    ),
  );

  /// Listen to the recording before moving on.
  Widget _reviewSection() {
    final total = _seconds * 1000.0;
    final at = _position.inMilliseconds.toDouble().clamp(0.0, total);
    return Box(
      radius: R.lg,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text('Review Recording', style: T.titleMd),
          Text(
            'Play it and check that you said everything correctly.',
            style: T.bodySm.copyWith(color: C.onSurfaceVariant),
          ),
          Row(
            spacing: 8,
            children: [
              PlayCircle(
                size: 48,
                icon: _playing ? Icons.pause : Icons.play_arrow,
                onTap: _togglePlayback,
              ),
              Expanded(
                child: Slider(
                  value: at,
                  max: total,
                  activeColor: C.primary,
                  inactiveColor: C.outlineVariant,
                  // Seeking works once playback has started.
                  onChanged: _playing || _paused
                      ? (v) {
                          final to = Duration(milliseconds: v.round());
                          setState(() => _position = to);
                          _guard(() => _player.seek(to));
                        }
                      : null,
                ),
              ),
              Text(
                '${_fmt(_position.inSeconds)} / ${_fmt(_seconds)}',
                style: T.monoSm,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailsSection() {
    final b = OutlineInputBorder(
      borderRadius: BorderRadius.circular(R.md),
      borderSide: const BorderSide(color: C.outlineVariant),
    );
    return Box(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          Text('Additional Task Details', style: T.headlineMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text('Additional Note', style: T.titleMd),
              TextField(
                controller: _note,
                minLines: 6,
                maxLines: 10,
                style: T.bodyLg.copyWith(fontSize: 17),
                cursorColor: C.primary,
                decoration: InputDecoration(
                  hintText:
                      'Add context, checklists, or written instructions...',
                  hintStyle: T.bodyLg
                      .copyWith(fontSize: 17)
                      .copyWith(color: C.onSurfaceVariant),
                  filled: true,
                  fillColor: C.surfaceLowest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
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
            spacing: 10,
            children: [
              Text('Priority', style: T.titleMd),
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
                          horizontal: 4,
                          vertical: 14,
                        ),
                        child: Center(
                          child: Text(
                            p,
                            maxLines: 1,
                            style: T.labelLg.copyWith(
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
            spacing: 10,
            children: [
              Text('Due Date (Optional)', style: T.titleMd),
              Box(
                radius: R.md,
                onTap: _pickDate,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _due == null ? 'No due date' : _fmtDate(_due!),
                      style: T.bodyLg.copyWith(fontSize: 17),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 24,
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