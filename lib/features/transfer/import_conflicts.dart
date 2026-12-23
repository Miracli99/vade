import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

class ImportConflicts extends StatelessWidget {
  final List<HeroSheet> conflicts;
  const ImportConflicts(this.conflicts, {super.key});
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Personnages déjà présents'),
    content: SingleChildScrollView(
      child: Text(conflicts.map((h) => h.name).join('\n')),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Conserver les miens'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Remplacer'),
      ),
    ],
  );
}
