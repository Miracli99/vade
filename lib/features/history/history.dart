import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import 'history_block.dart';

class History extends StatelessWidget {
  const History({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (final page in context.roster.content.history)
        ExpansionTile(
          title: Text(page['title']),
          subtitle: Text(page['description']),
          children: [
            for (final section in (page['sections'] as List))
              ExpansionTile(
                title: Text(section['title']),
                children: [
                  for (final block in section['content']) HistoryBlock(block),
                ],
              ),
          ],
        ),
    ],
  );
}
