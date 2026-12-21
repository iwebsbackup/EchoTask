import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _speed = '1.0x';
  DatabaseReference get _setting => FirebaseDatabase.instance.ref(
    'UserSettings/${FirebaseAuth.instance.currentUser!.uid}/defaultPlaybackSpeed',
  );

  @override
  void initState() {
    super.initState();
    _setting.get().then((s) {
      if (mounted && s.value != null) setState(() => _speed = '${(s.value as num).toDouble()}x');
    }, onError: (_) {});
  }

  Widget _card(List<Widget> children) => Box(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: children,
    ),
  );

  void _logout() {
    showEchoDialog<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Log out of EchoDesk?', style: T.headlineMd),
          Text(
            'You will need your company username and password to sign back in.',
            style: T.bodyMd.copyWith(color: C.onSurfaceVariant),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: EchoButton(
                  'Cancel',
                  bg: C.surfaceContainer,
                  fg: C.onSurface,
                  borderColor: C.outlineVariant,
                  style: T.labelMd,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: EchoButton(
                  'Log Out',
                  bg: C.error,
                  fg: C.onError,
                  style: T.labelMd,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  onTap: () async {
                    await AuthService.signOut();
                    if (!mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                      (r) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.surface,
      body: Column(
        children: [
          EchoHeader(
            left: Text('Profile & Settings', style: T.headlineMd),
            right: Text(
              'v2.4.1',
              style: T.monoSm.copyWith(color: C.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: PageBody(
              bottom: 96,
              children: [
                Box(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 12,
                    children: [
                      Avatar(AuthService.displayName, size: 64),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(AuthService.displayName, style: T.titleLg),
                            Text(
                              '@${AuthService.username}',
                              style: T.monoSm.copyWith(color: C.primary),
                            ),
                            Text(
                              FirebaseAuth.instance.currentUser?.email ?? '',
                              style: T.bodySm.copyWith(
                                color: C.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _card([
                  Text('Audio Playback', style: T.titleMd),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Default Playback Speed', style: T.bodyMd),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: C.surfaceLow,
                          borderRadius: BorderRadius.circular(R.sm),
                          border: Border.all(color: C.outlineVariant),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _speed,
                            isDense: true,
                            style: T.monoSm.copyWith(color: C.onSurface),
                            dropdownColor: C.surfaceLowest,
                            icon: const Icon(
                              Icons.expand_more,
                              size: 16,
                              color: C.onSurfaceVariant,
                            ),
                            items: const ['1.0x', '1.25x', '1.5x', '2.0x']
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _speed = v);
                              _setting.set(double.parse(v.replaceAll('x', '')));
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ]),
                _card([
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('App Version', style: T.bodyMd),
                      Text(
                        'EchoDesk 1.0.0',
                        style: T.monoSm.copyWith(color: C.onSurfaceVariant),
                      ),
                    ],
                  ),
                  EchoButton(
                    'Log Out',
                    icon: Icons.logout,
                    iconSize: 18,
                    bg: C.errorContainer,
                    fg: C.onErrorContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    onTap: _logout,
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}