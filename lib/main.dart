import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/casca.dart';
import 'ui/tema.dart';

void main() => runApp(const ProviderScope(child: StudyBuddyApp()));

class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StudyBuddy',
    debugShowCheckedModeBanner: false,
    theme: criarTema(),
    home: const Casca(),
  );
}
