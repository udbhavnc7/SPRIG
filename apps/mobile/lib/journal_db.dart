import 'dart:convert';
import 'package:drift/drift.dart';
import 'journal.dart';

class JournalDb extends GeneratedDatabase {
  JournalDb(super.executor);
  @override
  int get schemaVersion => 1;
  @override
  Iterable<TableInfo> get allTables => const [];
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(
        'CREATE TABLE draft (slot INTEGER PRIMARY KEY CHECK(slot=1), branch TEXT NOT NULL, version INTEGER NOT NULL, operation TEXT NOT NULL, session TEXT NOT NULL)',
      );
      await customStatement(
        'CREATE TABLE revision (id INTEGER PRIMARY KEY, parent INTEGER REFERENCES revision(id), body TEXT NOT NULL)',
      );
      await customStatement(
        'CREATE TABLE local_result (revision_id INTEGER PRIMARY KEY REFERENCES revision(id), body TEXT NOT NULL)',
      );
      for (final table in ['revision', 'local_result']) {
        for (final event in ['UPDATE', 'DELETE']) {
          await customStatement(
            "CREATE TRIGGER block_${table}_$event BEFORE $event ON $table BEGIN SELECT RAISE(ABORT, 'immutable record'); END",
          );
        }
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys=ON');
    },
  );
  Future<Journal> openBook() => transaction(() async {
    final draft = await customSelect('SELECT * FROM draft').getSingleOrNull();
    final book = Journal(branch: draft?.read<String>('branch'), persist: save);
    if (draft == null) return book;
    final revisions = await customSelect(
      'SELECT body FROM revision ORDER BY id',
    ).get();
    final results = await customSelect(
      'SELECT revision_id, body FROM local_result',
    ).get();
    book.restore(
      version: draft.read('version'),
      session: jsonDecode(draft.read('session')),
      revisions: revisions.map(
        (r) => Revision.read(jsonDecode(r.read('body'))),
      ),
      results: {
        for (final r in results)
          r.read<int>('revision_id'): LocalResult.read(
            jsonDecode(r.read('body')),
          ),
      },
    );
    return book;
  });

  Future<void> save(JournalWrite write) => transaction(() async {
    final row = await customSelect(
      'SELECT branch,version,operation FROM draft WHERE slot=1',
    ).getSingleOrNull();
    final version = row?.read<int>('version') ?? 0;
    if (row != null && row.read<String>('branch') != write.branch) {
      throw StateError('Different local branch');
    }
    if (version == write.version &&
        row?.read<String>('operation') == write.operation) {
      return;
    }
    if (version + 1 != write.version) {
      throw StateError('Draft changed in another writer');
    }
    final rev = write.revision;
    if (rev != null) {
      await customStatement(
        'INSERT INTO revision(id,parent,body) VALUES (?,?,?)',
        [rev.id, rev.parent, jsonEncode(rev.toJson())],
      );
    }
    if (write.result != null) {
      await customStatement(
        'INSERT INTO local_result(revision_id,body) VALUES (?,?)',
        [write.head, jsonEncode(write.result!.toJson())],
      );
    }
    await customStatement(
      'INSERT OR REPLACE INTO draft(slot,branch,version,operation,session) VALUES (1,?,?,?,?)',
      [write.branch, write.version, write.operation, write.session],
    );
  });
}
