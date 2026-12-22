import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import '../widgets/task_filters.dart';
import '../widgets/task_list.dart';

class SentTasksScreen extends StatelessWidget {
  const SentTasksScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: sentFilter,
    builder: (context, filter, _) => PageBody(
      bottom: 104,
      children: [
        TaskList(
          empty: 'No sent tasks',
          where: (t) => t.createdByMe && t.matches(filter),
        ),
      ],
    ),
  );
}