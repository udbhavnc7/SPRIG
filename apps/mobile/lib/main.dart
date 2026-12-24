import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'experiment.dart';
import 'lesson.dart';
import 'paper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final rows = readFixture(await rootBundle.loadString(fixtureAsset));
  runApp(Sprig(rows: rows));
}

class Sprig extends StatelessWidget {
  const Sprig({required this.rows, super.key, this.mode = ThemeMode.system});
  final List<Observation> rows;
  final ThemeMode mode;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sprig',
    debugShowCheckedModeBanner: false,
    theme: paperTheme(Brightness.light),
    darkTheme: paperTheme(Brightness.dark),
    themeMode: mode,
    home: Lesson(rows: rows),
  );
}
