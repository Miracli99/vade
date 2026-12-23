import 'package:material_ui/material_ui.dart';

import 'action_sheet.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});
  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      children: [
        for (final action in ['Dégâts', 'Soins', 'Bouclier'])
          TextButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => ActionSheet(action),
            ),
            child: Text(action),
          ),
      ],
    );
  }
}
