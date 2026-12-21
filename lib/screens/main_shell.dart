import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/floating_nav.dart';
import 'dashboard_screen.dart';
import 'inbox_screen.dart';
import 'sent_tasks_screen.dart';
import 'my_tasks_screen.dart';
import 'profile_screen.dart';

/// Lets any pushed screen switch the bottom tab (e.g. "Track in Sent Tasks").
final ValueNotifier<int> shellTab = ValueNotifier<int>(0);

/// Pops back to the shell and selects [tab].
void goToTab(BuildContext context, int tab) {
  shellTab.value = tab;
  Navigator.of(context).popUntil((r) => r.isFirst);
}

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.surface,
      body: ValueListenableBuilder<int>(
        valueListenable: shellTab,
        builder: (context, index, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: IndexedStack(
                  index: index,
                  children: const [
                    DashboardScreen(),
                    InboxScreen(),
                    SentTasksScreen(),
                    MyTasksScreen(),
                    ProfileScreen(),
                  ],
                ),
              ),
              FloatingNav(index: index, onTap: (i) => shellTab.value = i),
            ],
          );
        },
      ),
    );
  }
}
