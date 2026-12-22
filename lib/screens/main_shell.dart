import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/cards.dart';
import '../widgets/floating_nav.dart';
import 'create_voice_task_screen.dart';
import 'dashboard_screen.dart';
import 'employee_directory_screen.dart';
import 'profile_screen.dart';
import 'tasks_screen.dart';

/// Lets any pushed screen switch the bottom tab.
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
                    TasksScreen(),
                    EmployeeDirectoryScreen(),
                    ProfileScreen(),
                  ],
                ),
              ),
              FloatingNav(
                index: index,
                onTap: (i) => shellTab.value = i,
                onRecord: () => go(context, const CreateVoiceTaskScreen()),
              ),
            ],
          );
        },
      ),
    );
  }
}
