import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprig/experiment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Observation> rows;
  setUpAll(
    () async => rows = readFixture(await rootBundle.loadString(fixtureAsset)),
  );

  test('all 70 ordered days follow the stated synthetic recipe', () {
    expect(rows.length, 70);
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      final w = i % 7 >= 5 ? 1 : 0;
      expect(
        [r.day, r.weekend, r.casual, r.registered],
        [i, w, 14 + 21 * w + (13 * i) % 17, 75 - 43 * w + (7 * i) % 23],
      );
      expect(r.total, r.casual + r.registered);
    }
  });
  test('both final counts arrive only at the end of the hour', () {
    for (var i = 0; i < 60; i++) {
      expect(countsAvailable(i), isFalse);
    }
    expect(countsAvailable(60), isTrue);
  });
  for (final entry in {
    original: 0.0,
    calendarOnly: 5.857142857142857,
    (casual: true, registered: false): 6.3226513905369375,
    (casual: false, registered: true): 4.784681143948,
  }.entries) {
    test('QR fit matches independent reference for ${entry.key}', () {
      final fit = Fit.calculate(rows, entry.key);
      expect(fit.mae, closeTo(entry.value, 1e-8));
      expect(
        fit.estimates.map((e) => e.row.day),
        List.generate(14, (i) => 56 + i),
      );
      expect(fit.estimates.every((e) => e.value.isFinite), isTrue);
      if (entry.key == original) {
        expect(fit.estimates.every((e) => e.error < 1e-8), isTrue);
      }
    });
  }
}
