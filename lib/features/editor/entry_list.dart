import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import 'groups.dart';
import 'item_editor.dart';

class EntryList extends StatefulWidget {
  final Json draft;
  final String group;
  const EntryList(this.draft, this.group, {super.key});
  @override
  State<EntryList> createState() => _EntryListState();
}

class _EntryListState extends State<EntryList> {
  late final group = widget.group;
  late final entries = rows(widget.draft[group]).toList();
  void update(VoidCallback action) => setState(() {
    action();
    widget.draft[group] = entries;
  });
  Future<void> edit([int? index]) async {
    final result = await Navigator.push<Json>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ItemEditor(group, index == null ? newEntry(group) : entries[index]),
      ),
    );
    if (mounted && result != null) {
      update(() {
        if (index == null) {
          entries.add(result);
        } else {
          entries[index] = result;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        title: Text(groups[group]!),
        trailing: IconButton(
          tooltip: 'Ajouter • ${groups[group]}',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () => edit(),
        ),
      ),
      for (int i = 0; i < entries.length; i++)
        ListTile(
          title: Text(entries[i][nameKey(group)]),
          onTap: () => edit(i),
          trailing: IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (await context.confirm(
                    'Supprimer ?',
                    entries[i][nameKey(group)],
                    'Supprimer',
                  ) &&
                  mounted) {
                update(() => entries.removeAt(i));
              }
            },
          ),
        ),
    ],
  );
}
