import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/core/theme.dart';

class Artwork extends StatelessWidget {
  final String? id;
  final bool large;
  const Artwork(this.id, {this.large = false, super.key});
  @override
  Widget build(BuildContext context) {
    final media = context.roster.content.media;
    final item = media.catalog[id];
    const fallback = ColoredBox(
      color: Color(0xff111d29),
      child: Center(child: Icon(Icons.shield_outlined, color: gold)),
    );
    if (item == null) {
      return fallback;
    }
    final fit = large ? BoxFit.contain : BoxFit.cover;
    if (item['file'] case String path) {
      return Image.asset(
        'assets/${large ? path : item['thumb'] ?? path}',
        fit: fit,
        cacheWidth: large ? null : 320,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.file(
      media.file(id!, large ? '.webp' : '.thumb.webp'),
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
