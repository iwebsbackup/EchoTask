import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Floating pill bottom navigation: Home, Inbox, Sent (raised), My Tasks, Profile.
class FloatingNav extends StatelessWidget {
  const FloatingNav({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    return Positioned(
      left: 12,
      right: 12,
      bottom: 12 + inset,
      // Fixed-height bar: keep system font scale from overflowing it.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.0,
        child: SizedBox(
        height: 84,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // pill
            Positioned(
              top: 18,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                decoration: BoxDecoration(
                  color: C.surfaceLowest,
                  borderRadius: BorderRadius.circular(R.xl),
                  border: Border.all(color: C.outlineVariant),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 25,
                      spreadRadius: -5,
                      offset: Offset(0, 20),
                    ),
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 10,
                      spreadRadius: -6,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _item(0, 'Home', Icons.home_outlined, Icons.home),
                    _item(
                      1,
                      'Inbox',
                      Icons.inbox_outlined,
                      Icons.inbox,
                    ),
                    const Expanded(child: SizedBox()),
                    _item(3, 'My Tasks', Icons.checklist, Icons.checklist),
                    _item(4, 'Profile', Icons.person_outline, Icons.person),
                  ],
                ),
              ),
            ),
            // raised "Sent" button
            Positioned.fill(
              child: Padding(
                // 13 = border 1 + pill 8 + item 4, so labels share one line.
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 13),
                child: Row(
                  children: [
                    const Expanded(flex: 2, child: SizedBox()),
                    Expanded(child: _sent()),
                    const Expanded(flex: 2, child: SizedBox()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _item(
    int i,
    String label,
    IconData icon,
    IconData activeIcon, {
    bool dot = false,
  }) {
    final active = index == i;
    final color = active ? C.primary : C.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(R.md),
        onTap: () => onTap(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(active ? activeIcon : icon, size: 24, color: color),
                  if (dot)
                    Positioned(
                      top: -2,
                      right: -4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: C.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: C.surfaceLowest, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                label,
                style: T.labelSm.copyWith(
                  color: color,
                  fontVariations: [FontVariation('wght', active ? 600 : 500)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sent() {
    final active = index == 2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.max,
        spacing: 4,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: C.primary,
              shape: BoxShape.circle,
              border: Border.all(color: C.surface, width: 4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.send, size: 22, color: C.onPrimary),
          ),
          Text(
            'Sent',
            style: T.labelSm.copyWith(
              color: active ? C.primary : C.onSurfaceVariant,
              fontVariations: [FontVariation('wght', active ? 600 : 500)],
            ),
          ),
        ],
      ),
    );
  }
}
