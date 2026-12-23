import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../../core/tablet_columns.dart';
import '../editor/manage.dart';
import '../play/play_view.dart';
import '../play/combat_panel.dart';
import 'character_header.dart';

class SheetView extends StatefulWidget {
  final VoidCallback onDeleted;
  const SheetView(this.onDeleted, {super.key});
  @override
  State<SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends State<SheetView> {
  bool manage = false;
  @override
  Widget build(BuildContext context) {
    final id = context.roster.hero.id;
    return LayoutBuilder(
      builder: (context, size) {
        final wide = TabletColumns.fits(size);
        final switcher = Padding(
          padding: EdgeInsets.fromLTRB(wide ? 4 : 16, 8, wide ? 4 : 16, 0),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Jouer')),
                ButtonSegment(value: true, label: Text('Gérer')),
              ],
              selected: {manage},
              onSelectionChanged: (s) => setState(() => manage = s.first),
            ),
          ),
        );
        final details = manage
            ? Manage(widget.onDeleted)
            : PlayView(key: ValueKey(id), wide: wide);
        if (wide) {
          return TabletColumns(
            left: ListView(
              key: ValueKey(id),
              children: [
                const CharacterHeader(wide: true),
                switcher,
                const CombatPanel(),
              ],
            ),
            right: details,
          );
        }
        return Column(
          children: [
            const CharacterHeader(),
            switcher,
            Expanded(child: details),
          ],
        );
      },
    );
  }
}
