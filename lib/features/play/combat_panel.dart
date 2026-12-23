import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import 'resource_panel.dart';
import 'quick_actions.dart';
import 'stance_selector.dart';
import 'attribute_summary.dart';
import 'item_group.dart';

class CombatPanel extends StatelessWidget {
  const CombatPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final data = context.roster.hero.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        const ResourcePanel(),
        const QuickActions(),
        const StanceSelector(),
        const SizedBox(height: 12),
        const AttributeSummary(),
        if (MediaQuery.orientationOf(context) == Orientation.portrait)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: ItemGroup('skills', 'Compétences', wide: true),
          ),
        if ((data['bio'] ?? '').toString().trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              data['bio'],
              style: const TextStyle(height: 1.5, color: Color(0xffb8c4ce)),
            ),
          ),
      ],
    );
  }
}
