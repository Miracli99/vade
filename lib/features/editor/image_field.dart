import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../media/artwork.dart';
import '../media/gallery.dart';

class ImageField extends StatefulWidget {
  final Json draft;
  final String category;
  const ImageField(this.draft, this.category, {super.key});
  @override
  State<ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<ImageField> {
  @override
  Widget build(BuildContext context) => ListTile(
    leading: SizedBox.square(
      dimension: 50,
      child: Artwork(widget.draft['imageId']),
    ),
    title: const Text('Choisir une illustration'),
    trailing: widget.draft['imageId'] == null
        ? null
        : IconButton(
            tooltip: 'Retirer l’image',
            icon: const Icon(Icons.close),
            onPressed: () => setState(() => widget.draft.remove('imageId')),
          ),
    onTap: () async {
      final id = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Illustrations')),
            body: Gallery(category: widget.category),
          ),
        ),
      );
      if (mounted && id != null) {
        setState(() => widget.draft['imageId'] = id);
      }
    },
  );
}
