import 'package:material_ui/material_ui.dart';

import 'roster.dart';
import 'scope.dart';
import 'theme.dart';
import 'navigation.dart';

class Companion extends StatelessWidget {
  final Roster state;
  const Companion(this.state, {super.key});
  @override
  Widget build(BuildContext context) => Scope(
    roster: state,
    child: MaterialApp(
      theme: companionTheme,
      debugShowCheckedModeBanner: false,
      home: const Navigation(),
    ),
  );
}
