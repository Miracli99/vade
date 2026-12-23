import 'media_details.dart';
import 'origin_filter.dart';
import 'usage.dart';

import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';
import 'package:file_picker/file_picker.dart';

import 'artwork.dart';

class Gallery extends StatefulWidget {
  final String? category;
  final ValueChanged<int>? openHero;
  const Gallery({this.openHero, this.category, super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  static const groups = {
    'all': 'Tout',
    'character': 'Portraits',
    'equipment': 'Équipement',
    'spell': 'Dons',
    'inventory': 'Objets',
  };
  late String group = widget.category ?? 'character';
  String origin = 'all';
  String query = '';
  Future<void> add() async {
    final media = context.roster.content.media;
    try {
      final files = await FilePicker.pickFile(type: FileType.image);
      if (files == null) {
        return;
      }
      final id = await media.add(
        await files.readAsBytes(),
        files.name,
        group == "all" ? "character" : group,
      );
      if (!mounted) {
        return;
      }
      if (widget.category != null) {
        Navigator.pop(context, id);
      } else {
        setState(() {
          query = '';
          origin = 'custom';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Import de l’image impossible.')),
        );
      }
    }
  }

  Future<void> inspect(Json item) async {
    final String id = item['id'];
    if (widget.category != null) {
      Navigator.pop(context, id);
      return;
    }
    final state = context.roster;
    final media = state.content.media;
    final uses = findUsages(id, state.heroes);
    final remove = await showDialog<bool>(
      context: context,
      builder: (c) => MediaDetails(item, uses, (index) {
        Navigator.pop(c);
        widget.openHero?.call(index);
      }),
    );
    if (remove == true &&
        mounted &&
        await context.confirm(
          'Supprimer cette image ?',
          item['label'],
          'Supprimer',
        )) {
      try {
        await media.remove(id, state.heroes);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Suppression impossible.')),
          );
        }
      }
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = context.roster.content.media.catalog.values
        .where(
          (e) =>
              (group == 'all' || e['category'] == group) &&
              (origin == 'all' || (e['origin'] ?? 'builtin') == origin) &&
              "${e['label']} ${e['tags']}".toLowerCase().contains(query),
        )
        .toList()
        .reversed
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    suffixIcon: OriginFilter(
                      origin,
                      (v) => setState(() => origin = v),
                    ),
                    labelText: 'Rechercher une illustration',
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => query = v.toLowerCase()),
                ),
              ),
              IconButton(
                onPressed: add,
                tooltip: 'Importer une image',
                icon: const Icon(Icons.add_photo_alternate_outlined),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in groups.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: group == entry.key,
                    onSelected: (_) => setState(() => group = entry.key),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 160,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Artwork(items[i]['id']),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      color: Colors.black87,
                      padding: const EdgeInsets.all(5),
                      child: Text(
                        items[i]['label'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: Semantics(
                      button: true,
                      label: items[i]['label'],
                      child: InkWell(onTap: () => inspect(items[i])),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
