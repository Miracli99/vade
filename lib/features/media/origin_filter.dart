import 'package:material_ui/material_ui.dart';

class OriginFilter extends StatelessWidget {
  final String origin;
  final ValueChanged<String> onChange;
  const OriginFilter(this.origin, this.onChange, {super.key});
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Filtrer par origine',
    initialValue: origin,
    onSelected: onChange,
    icon: Icon(origin == 'all' ? Icons.filter_alt_outlined : Icons.filter_alt),
    itemBuilder: (_) => [
      for (final e in {
        'all': 'Toutes les images',
        'custom': 'Importées',
        'builtin': 'Intégrées',
      }.entries)
        CheckedPopupMenuItem(
          value: e.key,
          checked: e.key == origin,
          child: Text(e.value),
        ),
    ],
  );
}
