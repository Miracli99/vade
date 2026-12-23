import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

class DetailSection extends StatelessWidget {
  final bool wide, initiallyExpanded;
  final String title;
  final IconData icon;
  final List<Widget> children;
  const DetailSection({
    super.key,
    required this.wide,
    required this.title,
    required this.icon,
    required this.children,
    this.initiallyExpanded = false,
  });
  @override
  Widget build(BuildContext context) {
    final tile = ExpansionTile(
      title: Text(
        title,
        style: wide ? const TextStyle(fontSize: 18, fontFamily: 'serif') : null,
      ),
      leading: wide ? Icon(icon, color: gold, size: 21) : null,
      shape: wide ? const Border() : null,
      childrenPadding: wide
          ? const EdgeInsets.only(left: 8, right: 8, bottom: 8)
          : null,
      initiallyExpanded: initiallyExpanded,
      children: children,
    );
    if (!wide) {
      return tile;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }
}
