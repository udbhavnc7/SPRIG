import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprig/experiment.dart';
import 'package:sprig/journal.dart';
import 'package:sprig/journal_db.dart';

void main() {
  test(
    'reopening restores the exact draft, immutable lineage and pinned run',
    () async {
      final folder = await Directory.systemTemp.createTemp('sprig-journal-');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/notebook.sqlite');
      final rows = readFixture(
        File('../../lessons/bike/observations.csv').readAsStringSync(),
      );
      var db = JournalDb(NativeDatabase(file));
      var book = await db.openBook();
      book.navigate(LessonStep.predict);
      book.setClock(13);
      book.guess('Fall');
      book.writeReason('A deliberate prediction.\nKeep both lines.');
      book.keepPrediction();
      final branch = book.branch;
      final first = book.head;
      book.edit((casual: true, registered: false));
      final second = book.head;
      book.run(rows);
      book.selectSample(6);
      book.writeExplanation('The registered count arrives too late.');
      await book.flush();
      await db.close();

      db = JournalDb(NativeDatabase(file));
      book = await db.openBook();
      expect(book.branch, branch);
      expect(book.head, second);
      expect(book.current!.parent, first);
      expect(book.prediction, 'Fall');
      expect(book.reason, 'A deliberate prediction.\nKeep both lines.');
      expect(book.step, LessonStep.compare);
      expect(book.minute, 13);
      expect(book.sample, 6);
      expect(book.result!.variation.estimates[6].row.day, 62);
      expect(book.explanation, 'The registered count arrives too late.');
      book.undo();
      expect(book.head, first);
      expect(book.inputs, original);
      expect(book.result, isNull);
      book.edit(calendarOnly);
      expect(book.head, isNot(second));
      expect(book.current!.parent, first);
      book.reopen(second!);
      expect(book.inputs, (casual: true, registered: false));
      expect(book.result!.variation.mae, closeTo(6.3226513905, 1e-8));
      await book.flush();
      await db.close();
    },
  );
  test(
    'a failed transaction keeps queued edits and retries in order',
    () async {
      final db = JournalDb(NativeDatabase.memory());
      addTearDown(db.close);
      var fail = true;
      final book = Journal(
        persist: (write) async {
          if (fail) throw StateError('Disk temporarily unavailable');
          await db.save(write);
        },
      );
      book.guess('Rise');
      book.writeReason('Save every character');
      book.keepPrediction();
      book.edit(calendarOnly);
      await book.flush();
      expect(book.saveError, isNotNull);
      expect(book.saving, isTrue);
      expect(await db.customSelect('SELECT * FROM draft').get(), isEmpty);
      fail = false;
      await book.flush();
      final restored = await db.openBook();
      expect(restored.head, book.head);
      expect(restored.reason, 'Save every character');
      expect(restored.inputs, calendarOnly);
      expect(book.saving, isFalse);
      expect(book.saveError, isNull);
    },
  );

  test('lost acknowledgement retries without a duplicate revision', () async {
    final db = JournalDb(NativeDatabase.memory());
    addTearDown(db.close);
    var loseReply = true;
    final book = Journal(
      persist: (write) async {
        await db.save(write);
        if (loseReply) {
          loseReply = false;
          throw StateError('Lost acknowledgement');
        }
      },
    );
    book.keepPrediction(skip: true);
    await book.flush();
    expect(book.saveError, isNotNull);
    await book.flush();
    expect(book.saveError, isNull);
    expect((await db.openBook()).history.length, 1);
  });

  test(
    'immutable rows reject replacement and competing saves roll back',
    () async {
      final db = JournalDb(NativeDatabase.memory());
      addTearDown(db.close);
      final book = await db.openBook();
      book.keepPrediction(skip: true);
      await book.flush();
      final stale = await db.openBook();
      book.edit(calendarOnly);
      await book.flush();
      stale.edit((casual: true, registered: false));
      await stale.flush();
      expect(stale.saveError, isNotNull);
      expect((await db.openBook()).inputs, calendarOnly);
      expect((await db.openBook()).history.length, 2);
      await expectLater(
        db.customStatement("UPDATE revision SET body='{}'"),
        throwsA(anything),
      );
      await expectLater(
        db.customStatement('DELETE FROM revision'),
        throwsA(anything),
      );
      expect((await db.openBook()).history.length, 2);
    },
  );

  test(
    'unsubmitted prediction text survives reopening before a fork',
    () async {
      final db = JournalDb(NativeDatabase.memory());
      addTearDown(db.close);
      final book = await db.openBook();
      book.navigate(LessonStep.predict);
      book.guess('Stay similar');
      for (final text in ['a', 'ab', 'abc', 'ಕನ್ನಡ 🌱']) {
        book.writeReason(text);
      }
      await book.flush();
      final restored = await db.openBook();
      expect(restored.head, isNull);
      expect(restored.step, LessonStep.predict);
      expect(restored.prediction, 'Stay similar');
      expect(restored.reason, 'ಕನ್ನಡ 🌱');
    },
  );
  test('interrupted draft update rolls back the revision insert', () async {
    final db = JournalDb(NativeDatabase.memory());
    addTearDown(db.close);
    final book = await db.openBook();
    await db.customStatement(
      "CREATE TRIGGER fail_save BEFORE INSERT ON draft BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );
    book.keepPrediction(skip: true);
    await book.flush();
    expect(book.saveError, isNotNull);
    expect(await db.customSelect('SELECT * FROM revision').get(), isEmpty);
    await db.customStatement('DROP TRIGGER fail_save');
    await book.flush();
    expect((await db.openBook()).head, 1);
  });
}
