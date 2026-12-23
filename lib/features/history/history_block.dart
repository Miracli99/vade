import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

class HistoryBlock extends StatelessWidget {
  final Json block;
  const HistoryBlock(this.block, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (block['imageId'] case String id)
          Image.asset('assets/$id', cacheWidth: 720),
        if (block['title'] != null)
          Text(block['title'], style: Theme.of(context).textTheme.titleLarge),
        if (block['subtitle'] != null) Text(block['subtitle']),
        if (block['text'] != null)
          Text(
            block['text'],
            style: TextStyle(
              height: 1.55,
              fontStyle: block['type'] == 'quote'
                  ? FontStyle.italic
                  : FontStyle.normal,
            ),
          ),
        if (block['caption'] != null)
          Text(
            block['caption'],
            style: Theme.of(context).textTheme.labelMedium,
          ),
        for (final sub in rows(block['subclasses']))
          ListTile(title: Text(sub['name']), subtitle: Text(sub['text'])),
      ],
    ),
  );
}
