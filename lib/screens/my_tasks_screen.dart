import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import '../widgets/task_filters.dart';
import '../widgets/task_list.dart';

class MyTasksScreen extends StatelessWidget {
  const MyTasksScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([myCategory, myFilter]),
    builder: (context, _) => PageBody(
      bottom: 104,
      children: [
        TaskList(
          empty: 'No tasks here',
          where: (t) {
            final inCat = myCategory.value == myCategories[0]
                ? t.mine
                : myCategory.value == myCategories[1]
                ? t.forwardedByMe
                : t.createdByMe;
            return inCat && t.matches(myFilter.value);
          },
        ),
      ],
    ),
  );
}