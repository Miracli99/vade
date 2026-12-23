import 'package:material_ui/material_ui.dart';

class TabletColumns extends StatelessWidget {
  final Widget left, right;
  const TabletColumns({super.key, required this.left, required this.right});
  static bool fits(BoxConstraints size) =>
      size.maxWidth >= 760 && size.maxHeight >= 540;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final inset = size.maxWidth >= 1000 ? 24.0 : 12.0;
      return Padding(
        padding: EdgeInsets.fromLTRB(inset, 8, inset, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: (size.maxWidth * .44).clamp(330.0, 480.0),
              child: PrimaryScrollController.none(child: left),
            ),
            SizedBox(width: inset),
            Expanded(child: PrimaryScrollController.none(child: right)),
          ],
        ),
      );
    },
  );
}
