import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../features/home/home.dart';
import '../features/updates/update_dialog.dart';
import '../features/updates/update_service.dart';
import '../features/characters/sheet.dart';
import '../features/history/history.dart';
import '../features/media/gallery.dart';
import '../features/transfer/backup_screen.dart';

class Navigation extends StatefulWidget {
  const Navigation({super.key});
  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  int tab = 0;
  @override
  void initState() {
    super.initState();
    if (UpdateService.channel.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          UpdateDialog.check(context, context.roster.content.data['version']);
        }
      });
    }
  }

  static const labels = ['Accueil', 'Personnages', 'Histoire', 'Médiathèque'];
  static const icons = [
    Icons.home_outlined,
    Icons.people_outline,
    Icons.menu_book,
    Icons.photo_library_outlined,
  ];
  @override
  Widget build(BuildContext context) {
    final state = context.roster;
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) {
          setState(() => tab = 0);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tab == 0 ? 'Vade Retro' : labels[tab],
            style: const TextStyle(fontFamily: 'serif'),
          ),
          actions: [
            IconButton(
              tooltip: 'Données et sauvegardes',
              icon: Icon(
                state.mirror?.pending == true
                    ? Icons.sync_problem
                    : Icons.save_outlined,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BackupScreen()),
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            for (int i = 0; i < 4; i++)
              NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tab == 2 ? 780 : 1280),
            child: AbsorbPointer(
              absorbing: state.busy,
              child: switch (tab) {
                0 => Home((index) {
                  state.select(index);
                  setState(() => tab = 1);
                }),
                1 => SheetView(() => setState(() => tab = 0)),
                2 => const History(),
                _ => Gallery(
                  openHero: (index) {
                    state.select(index);
                    setState(() => tab = 1);
                  },
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
