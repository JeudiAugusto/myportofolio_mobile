import '../screens/experience_list_screen.dart';
import '../services/auth_guard.dart';
import '../screens/project_list_screen.dart';
import '../services/auth_state.dart';

import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  void _navigate(BuildContext context, Widget page) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) => Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
          ),
          child: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Portfolio',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Explore personal projects and experiences!',
                  style: TextStyle(fontSize: 15, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: const Text('Home'),
          onTap: () => _navigate(context, const MyHomePage()),
        ),
        ListTile(
          title: const Text('Lihat Proyek'),
          leading: const Icon(Icons.folder_outlined),
          onTap: () => _navigate(context, const ProjectListScreen()),
        ),
        ListTile(
          title: Text(
            context.watch<AuthState?>()?.isLoggedIn == true
                ? 'Logout'
                : 'Login',
          ),
          onTap: () async {
            if (context.read<AuthState>().isLoggedIn) {
              await signOut(context);
            } else {
              await ensureLoggedIn(context);
            }
            if (context.mounted) Navigator.pop(context);
          },
        ),
        ListTile(
          leading: const Icon(Icons.add_circle_outline),
          title: const Text('Add Project'),
          onTap: () async {
            if (await ensureLoggedIn(context) && context.mounted) {
              _navigate(context, const ProjectFormPage());
            }
          },
        ),
        ListTile(
          title: const Text('Lihat Experience'),
          leading: const Icon(Icons.work_outline),
          onTap: () => _navigate(context, const ExperienceListScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.work_history_outlined),
          title: const Text('Add Experience'),
          onTap: () async {
            if (await ensureLoggedIn(context) && context.mounted) {
              _navigate(context, const ExperienceFormPage());
            }
          },
        ),
      ],
    ),
  );
}
