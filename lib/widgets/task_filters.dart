import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'common.dart';

const myCategories = ['Assigned to Me', 'Forwarded by Me', 'Created by Me'];

final inboxFilter = ValueNotifier<String>('All');
final myCategory = ValueNotifier<String>(myCategories.first);
final myFilter = ValueNotifier<String>('All');
final sentFilter = ValueNotifier<String>('All');

const _statuses = [
  'All',
  'New',
  'Acknowledged',
  'In Progress',
  'Completed',
  'Forwarded',
];

/// Filter groups for each tab (0 Inbox, 1 My Tasks, 2 Sent). Chains has none.
List<(String, List<String>, ValueNotifier<String>)> filtersFor(int tab) =>
    switch (tab) {
      0 => [('Status', _statuses, inboxFilter)],
      1 => [
        ('Show', myCategories, myCategory),
        (
          'Status',
          const ['All', 'Pending', 'In Progress', 'Completed', 'Overdue'],
          myFilter,
        ),
      ],
      2 => [('Status', _statuses, sentFilter)],
      _ => [],
    };

/// Filter icon beside the tab pills; a dot shows that a filter is applied.
class FilterButton extends StatelessWidget {
  const FilterButton({super.key, required this.tab});
  final int tab;

  @override
  Widget build(BuildContext context) {
    final groups = filtersFor(tab);
    return ListenableBuilder(
      listenable: Listenable.merge([for (final g in groups) g.$3]),
      builder: (context, _) => Semantics(
        button: true,
        label: 'Filter',
        child: SizedBox(
          width: 40,
          height: 40,
          child: Box(
            radius: R.full,
            onTap: () => _open(context, groups),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const CustomPaint(
                  size: Size.square(22),
                  painter: _FilterIconPainter(),
                ),
                if (groups.any((g) => g.$3.value != g.$2.first))
                  const Positioned(
                    top: 7,
                    right: 7,
                    child: CircleAvatar(radius: 4, backgroundColor: C.accent),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(
    BuildContext context,
    List<(String, List<String>, ValueNotifier<String>)> groups,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: C.surfaceLowest,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: ListenableBuilder(
            listenable: Listenable.merge([for (final g in groups) g.$3]),
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final (title, options, value) in groups) ...[
                  Text(title, style: T.screenTitle.copyWith(fontSize: 22)),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final o in options)
                        FilterPill(
                          o,
                          selected: value.value == o,
                          style: T.labelLg.copyWith(fontSize: 17),
                          onTap: () => value.value = o,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hugeicons "filter-horizontal" (stroke rounded), drawn on its 24px grid.
class _FilterIconPainter extends CustomPainter {
  const _FilterIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = C.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    void line(double x1, double x2, double y) =>
        canvas.drawLine(Offset(x1, y), Offset(x2, y), paint);
    line(3, 6, 7);
    line(15, 21, 7);
    line(3, 9, 17);
    line(18, 21, 17);
    canvas.drawCircle(const Offset(9, 7), 3, paint);
    canvas.drawCircle(const Offset(15, 17), 3, paint);
  }

  @override
  bool shouldRepaint(_FilterIconPainter oldDelegate) => false;
}