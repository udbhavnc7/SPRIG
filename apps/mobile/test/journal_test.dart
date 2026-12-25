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
}
