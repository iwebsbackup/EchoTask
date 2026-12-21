import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'notify_service.dart';

import 'upload_service.dart';

class Person {
  const Person(this.uid, this.name, this.email);
  final String uid;
  final String name;
  final String email;
}

class TaskService {
  TaskService._();
  static FirebaseDatabase get _db => FirebaseDatabase.instance;
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  /// Everyone who has logged in at least once, except me.
  static Stream<List<Person>> people() =>
      _db.ref('Directory').onValue.map((e) {
        final list = [
          for (final c in e.snapshot.children)
            if (c.key != _uid && c.child('username').value != 'admin')
              Person(
                c.key!,
                '${c.child('username').value}',
                '${c.child('email').value}',
              ),
        ];
        return list..sort((a, b) => a.name.compareTo(b.name));
      });

  static Future<String> create({
    required Person to,
    required String filePath,
    required int seconds,
    required String note,
    required String priority,
    DateTime? due,
  }) async {
    final counter = await _db
        .ref('counters/task')
        .runTransaction(
          (v) => Transaction.success(((v as int?) ?? 10000) + 1),
        );
    final id = 'TSK-${counter.snapshot.value}';
    final size = await File(filePath).length();
    // Upload first: no audio means no task.
    final audio = await UploadService.audio(id, filePath);

    final me = FirebaseAuth.instance.currentUser!.email!.split('@').first;
    const now = ServerValue.timestamp;
    final event = _db.ref('TaskEvents/$id').push().key!;
    try {
      await _db.ref().update({
        'Tasks/$id': {
          'taskId': id,
          'originalCreatorId': _uid,
          'originalCreatorName': me,
          'originalAudioPath': audio.url,
          'originalAudioDuration': seconds,
          'originalAudioSize': size,
          'originalNote': note,
          'priority': priority,
          'dueDate': due?.millisecondsSinceEpoch,
          'initialRecipientId': to.uid,
          'currentAssigneeId': to.uid,
          'status': 'New',
          'createdAt': now,
          'updatedAt': now,
        },
        'TaskEvents/$id/$event': {
          'eventId': event,
          'taskId': id,
          'fromEmployeeId': _uid,
          'toEmployeeId': to.uid,
          'action': 'Created',
          'additionalNote': note,
          'timestamp': now,
          'resultingStatus': 'New',
        },
        'EmployeeTasks/${to.uid}/$id': {
          'relationship': 'assigned',
          'isRead': false,
          'receivedAt': now,
        },
        'EmployeeTasks/$_uid/$id': {
          'relationship': 'created',
          'isRead': true,
          'receivedAt': now,
        },
      });
    } catch (_) {
      await UploadService.delete(audio.name).catchError((_) {});
      rethrow;
    }
    await NotifyService.send(id, 'sent you a voice task');
    return id;
  }

  /// Same task and audio; only the assignee changes and history grows.
  static Future<void> forward(String id, Person to, String note) async {
    final event = _db.ref('TaskEvents/$id').push().key!;
    const now = ServerValue.timestamp;
    await _db.ref().update({
      'Tasks/$id/currentAssigneeId': to.uid,
      'Tasks/$id/status': 'Forwarded',
      'Tasks/$id/updatedAt': now,
      'TaskEvents/$id/$event': {
        'eventId': event,
        'taskId': id,
        'fromEmployeeId': _uid,
        'toEmployeeId': to.uid,
        'action': 'Forwarded',
        'additionalNote': note,
        'timestamp': now,
        'resultingStatus': 'Forwarded',
      },
      // Child paths keep the 'forwarded' flag if a task comes back.
      'EmployeeTasks/${to.uid}/$id/relationship': 'assigned',
      'EmployeeTasks/${to.uid}/$id/isRead': false,
      'EmployeeTasks/${to.uid}/$id/receivedAt': now,
      'EmployeeTasks/$_uid/$id/forwarded': true,
    });
    await NotifyService.send(id, 'forwarded this task to ${to.name}');
  }
}
