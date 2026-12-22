import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Floating 4+1 nav: Home, Tasks, raised Voice Record orb, Team, Profile.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.index,
    required this.onTap,
    required this.onRecord,
  });
  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    return Positioned(
      left: 16,
      right: 16,
      bottom: 12 + inset,
      // Fixed-height bar: keep system font scale from overflowing it.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.0,
        child: SizedBox(
          height: 88,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 68,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: C.surfaceLowest,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: C.outlineVariant),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F004331),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _item(0, 'Home', Icons.home_outlined),
                      _item(1, 'Tasks', Icons.task_outlined),
                      const SizedBox(width: 68),
                      _item(2, 'Team', Icons.group_outlined),
                      _item(3, 'Profile', Icons.account_circle_outlined),
                    ],
                  ),
                ),
              ),
              Align(alignment: Alignment.topCenter, child: _orb()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, String label, IconData icon) {
    final active = index == i;
    final color = active ? C.primary : C.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(R.xl),
          onTap: () => onTap(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Icon(icon, size: 24, color: color),
              Text(label, style: T.labelSm.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orb() => Semantics(
    button: true,
    label: 'Record voice task',
    child: Material(
      color: C.accent,
      elevation: 6,
      shape: const CircleBorder(
        side: BorderSide(color: C.surfaceLowest, width: 4),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onRecord,
        child: const SizedBox(
          width: 62,
          height: 62,
          child: Icon(Icons.mic, size: 26, color: C.onAccent),
        ),
      ),
    ),
  );
}