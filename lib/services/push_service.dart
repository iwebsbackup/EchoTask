import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

/// Needed so foreground banners can show without a BuildContext.
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Must be top-level. Android shows the notification itself when app is
/// background/killed (message has a `notification` block), so nothing to do.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

/// FCM token handling. Tokens live at FcmTokens/{uid}/{token} = true.
/// Server (EchoTask/push.php on gmtfindia.com) reads them and sends the push.
class PushService {
  PushService._();

  static final _pushUrl = Uri.parse('https://gmtfindia.com/EchoTask/push.php');
  static final _fcm = FirebaseMessaging.instance;
  static String? _token;
  static bool _started = false;

  static Future<void> init() async {
    if (_started) return;
    _started = true;

    // Android 13+ asks for POST_NOTIFICATIONS here.
    await _fcm.requestPermission();

    // Register on every login / app start with a logged-in user.
    FirebaseAuth.instance.authStateChanges().listen((u) {
      if (u != null) _saveToken();
    });
    _fcm.onTokenRefresh.listen((t) {
      _token = t;
      _saveToken();
    });

    // App open: Android does not show a system banner, so show our own.
    FirebaseMessaging.onMessage.listen((m) {
      final n = m.notification;
      if (n == null) return;
      messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              '${n.title ?? ''}\n${n.body ?? ''}'.trim(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
    });
  }

  static Future<void> _saveToken() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      _token ??= await _fcm.getToken();
      if (_token == null) return;
      await FirebaseDatabase.instance.ref('FcmTokens/$uid/$_token').set(true);
    } catch (_) {}
  }

  /// Call BEFORE signOut so this phone stops getting old user's pushes.
  static Future<void> removeToken() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final t = _token ?? await _fcm.getToken();
      if (uid != null && t != null) {
        await FirebaseDatabase.instance.ref('FcmTokens/$uid/$t').remove();
      }
    } catch (_) {}
  }

  /// Asks the server to push this event to the rest of the task chain.
  /// Never throws: push failing must not break the task action.
  static Future<void> notifyServer(
    String taskId,
    String message,
    String type,
  ) async {
    try {
      final idToken = await FirebaseAuth.instance.currentUser!.getIdToken();
      await http
          .post(
            _pushUrl,
            body: {
              'token': idToken!,
              'taskId': taskId,
              'message': message,
              'type': type,
            },
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {}
  }
}
