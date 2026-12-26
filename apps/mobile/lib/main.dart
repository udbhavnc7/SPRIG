import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'experiment.dart';
import 'journal.dart';
import 'journal_db.dart';
import 'lesson.dart';
import 'paper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Startup());
}

class _Startup extends StatefulWidget {
  const _Startup();
  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<(List<Observation>, Journal)> opening = _load();
  Future<(List<Observation>, Journal)> _load() async {
    final rows = readFixture(await rootBundle.loadString(fixtureAsset));
    final directory = await getApplicationSupportDirectory();
    final db = JournalDb(
      NativeDatabase.createInBackground(File('${directory.path}/sprig.sqlite')),
    );
    try {
      return (rows, await db.openBook());
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: opening,
    builder: (context, state) {
      final loaded = state.data;
      if (loaded != null) return Sprig(rows: loaded.$1, book: loaded.$2);
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: paperTheme(Brightness.light),
        darkTheme: paperTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: state.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Your local notebook could not be opened.'),
                        TextButton(
                          onPressed: () => setState(() => opening = _load()),
                          child: const Text('Try again'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Opening local notebook',
                    ),
            ),
          ),
        ),
      );
    },
  );
}

class Sprig extends StatelessWidget {
  const Sprig({
    required this.rows,
    required this.book,
    super.key,
    this.mode = ThemeMode.system,
  });
  final List<Observation> rows;
  final Journal book;
  final ThemeMode mode;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sprig',
    debugShowCheckedModeBanner: false,
    theme: paperTheme(Brightness.light),
    darkTheme: paperTheme(Brightness.dark),
    themeMode: mode,
    home: Lesson(rows: rows, book: book),
  );
}
