import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/common.dart';
import 'task_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final _ref = FirebaseDatabase.instance.ref(
    'Notifications/${FirebaseAuth.instance.currentUser!.uid}',
  );
  late final _stream = _ref.onValue;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.surface,
    body: StreamBuilder<DatabaseEvent>(
      stream: _stream,
      builder: (context, snap) {
        final items = [...?snap.data?.snapshot.children].reversed.toList();
        return Column(
          children: [
            EchoHeader(
              left: Row(
                spacing: 8,
                children: [
                  const BackBox(),
                  Text('Notifications', style: T.screenTitle),
                ],
              ),
              right: TextButton(
                onPressed: () {
                  for (final n in items) {
                    n.ref.child('isRead').set(true);
                  }
                },
                child: const Text('Mark all read'),
              ),
            ),
            Expanded(
              child: PageBody(
                bottom: 48,
                spacing: 8,
                children: [
                  if (snap.hasError)
                    EmptyNote('Could not load: ${snap.error}')
                  else if (items.isEmpty)
                    const EmptyNote('No notifications'),
                  for (final n in items)
                    Box(
                      borderColor: n.child('isRead').value == true
                          ? C.outlineVariant
                          : C.primary,
                      padding: const EdgeInsets.all(12),
                      onTap: () {
                        n.ref.child('isRead').set(true);
                        go(
                          context,
                          TaskDetailsScreen(
                            taskId: '${n.child('taskId').value}',
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 4,
                        children: [
                          Text('${n.child('title').value}', style: T.titleMd),
                          Text('${n.child('message').value}', style: T.bodySm),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}