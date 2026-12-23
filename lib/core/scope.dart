import 'package:material_ui/material_ui.dart';

import 'roster.dart';
import '../features/characters/hero_sheet.dart';

class Scope extends InheritedNotifier<Roster> {
  const Scope({super.key, required Roster roster, required super.child})
    : super(notifier: roster);
}

extension Campaign on BuildContext {
  Roster get roster => dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
  Future<bool> persist(HeroSheet sheet) async {
    try {
      await roster.save(sheet);
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(this).showSnackBar(
          const SnackBar(
            content: Text('Échec de la sauvegarde. Modification annulée.'),
          ),
        );
      }
      return false;
    }
  }

  Future<bool> confirm(String title, String message, String action) async =>
      await showDialog<bool>(
        context: this,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}
