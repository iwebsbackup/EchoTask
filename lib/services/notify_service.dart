import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

/// In-app notification records (not push).
class NotifyService {
  NotifyService._();

  /// Tells everyone in the task chain except me. Never fails the main action.
  static Future<void> send(String taskId, String message) async {
    try {
      final db = FirebaseDatabase.instance;
      final me = FirebaseAuth.instance.currentUser!;
      final events = await db.ref('TaskEvents/$taskId').get();
      final ids = <String>{
        for (final e in events.children)
          for (final k in ['fromEmployeeId', 'toEmployeeId'])
            if (e.child(k).value != null) '${e.child(k).value}',
      }..remove(me.uid);
      final by = me.email!.split('@').first;
      for (final id in ids) {
        await db.ref('Notifications/$id').push().set({
          'taskId': taskId,
          'title': taskId,
          'message': '$by $message',
          'isRead': false,
          'createdAt': ServerValue.timestamp,
        });
      }
    } catch (_) {}
  }
}
