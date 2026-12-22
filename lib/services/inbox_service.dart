import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'notify_service.dart';

class InboxTask {
  InboxTask(
    this.id,
    Map data, {
    required this.unread,
    required this.receivedAt,
    required String me,
    required this.forwardedByMe,
  }) : mine = data['currentAssigneeId'] == me,
       createdByMe = data['originalCreatorId'] == me,
       assigneeId = '${data['currentAssigneeId']}',
       initialId = '${data['initialRecipientId']}',
       updatedAt = (data['updatedAt'] as int?) ?? 0,
       person = _cap('${data['originalCreatorName']}'),
       priority = '${data['priority']}',
       status = '${data['status']}',
       note = '${data['originalNote'] ?? ''}',
       audioUrl = '${data['originalAudioPath']}',
       seconds = (data['originalAudioDuration'] as int?) ?? 0,
       dueAt = data['dueDate'] as int?;

  final String id, person, priority, status, note, audioUrl;
  final int seconds, receivedAt;
  final int? dueAt;
  final bool unread, mine, createdByMe, forwardedByMe;
  final String assigneeId, initialId;
  final int updatedAt;

  bool matches(String filter) => switch (filter) {
    'All' => true,
    'Pending' => const ['New', 'Acknowledged', 'Forwarded'].contains(status),
    'Overdue' =>
      status != 'Completed' &&
          dueAt != null &&
          dueAt! < DateTime.now().millisecondsSinceEpoch,
    _ => status == filter,
  };

  static String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _date(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${_two(d.day)}/${_two(d.month)} ${_two(d.hour)}:${_two(d.minute)}';
  }

  String get avatar => person;
  String get duration => '${_two(seconds ~/ 60)}:${_two(seconds % 60)}';
  String get stamp => _date(receivedAt);
  String get due => dueAt == null ? 'No due date' : 'Due ${_date(dueAt!)}';
}

class InboxService {
  InboxService._();
  static FirebaseDatabase get _db => FirebaseDatabase.instance;
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  /// Tasks where I am the current assignee.
  static Stream<List<InboxTask>> watch() =>
      watchAll().map((l) => l.where((t) => t.mine).toList());

  /// Every task I created, received or forwarded; newest first.
  static Stream<List<InboxTask>> watchAll() {
    final uid = _uid;
    final subs = <String, StreamSubscription<DatabaseEvent>>{};
    final meta = <String, Map>{};
    final tasks = <String, Map>{};
    StreamSubscription<DatabaseEvent>? index;
    late final StreamController<List<InboxTask>> out;

    void emit() {
      // Wait until every task has arrived once.
      if (meta.keys.any((id) => !tasks.containsKey(id))) return;
      final list = [
        for (final e in meta.entries)
          if (tasks[e.key]!.isNotEmpty)
            InboxTask(
              e.key,
              tasks[e.key]!,
              me: uid,
              forwardedByMe:
                  e.value['forwarded'] == true ||
                  e.value['relationship'] == 'forwarded',
              unread: e.value['isRead'] != true,
              receivedAt: (e.value['receivedAt'] as int?) ?? 0,
            ),
      ]..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
      out.add(list);
    }

    out = StreamController<List<InboxTask>>(
      onListen: () {
        index = _db.ref('EmployeeTasks/$uid').onValue.listen((event) {
          meta.clear();
          for (final c in event.snapshot.children) {
            final v = c.value as Map;
            meta[c.key!] = v;
            subs[c.key!] ??= _db.ref('Tasks/${c.key}').onValue.listen((t) {
              tasks[c.key!] = (t.snapshot.value as Map?) ?? {};
              emit();
            }, onError: out.addError);
          }
          emit();
        }, onError: out.addError);
      },
      onCancel: () async {
        await index?.cancel();
        for (final s in subs.values) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  static Future<void> markRead(String id) =>
      _db.ref('EmployeeTasks/$_uid/$id/isRead').set(true);

  static Future<void> acknowledge(String id) => setStatus(id, 'Acknowledged');

  static Future<void> setStatus(String id, String status) async {
    final event = _db.ref('TaskEvents/$id').push().key!;
    const now = ServerValue.timestamp;
    await _db.ref().update({
      'Tasks/$id/status': status,
      'Tasks/$id/updatedAt': now,
      if (status == 'Completed') 'Tasks/$id/completedAt': now,
      if (status == 'Completed') 'Tasks/$id/completedBy': _uid,
      'TaskEvents/$id/$event': {
        'eventId': event,
        'taskId': id,
        'fromEmployeeId': _uid,
        'action': status,
        'timestamp': now,
        'resultingStatus': status,
      },
    });
    await NotifyService.send(id, 'marked it $status');
  }
}
