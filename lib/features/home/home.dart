import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../../core/tablet_columns.dart';
import 'hero_card.dart';
import 'active_card.dart';
import 'roster_heading.dart';

class Home extends StatelessWidget {
  final ValueChanged<int> play;
  const Home(this.play, {super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.roster;
    final active = ActiveCard(state.hero, () => play(state.selected));
    return LayoutBuilder(
      builder: (context, size) {
        final wide = TabletColumns.fits(size);
        final roster = ListView.builder(
          padding: wide ? EdgeInsets.zero : const EdgeInsets.all(14),
          itemCount: state.heroes.length + (wide ? 0 : 1),
          itemBuilder: (context, i) {
            final position = wide ? i : i - 1;
            if (position < 0) {
              return active;
            }
            if (position == 0) {
              return RosterHeading(play);
            }
            final index = position - 1 >= state.selected
                ? position
                : position - 1;
            return HeroCard(state.heroes[index], () => play(index));
          },
        );
        if (!wide) {
          return roster;
        }
        return TabletColumns(
          left: SingleChildScrollView(child: active),
          right: roster,
        );
      },
    );
  }
}
