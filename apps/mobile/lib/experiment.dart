import 'package:data/matrix.dart';
import 'package:data/type.dart';

typedef Inputs = ({bool casual, bool registered});
const original = (casual: true, registered: true);
const calendarOnly = (casual: false, registered: false);
const trainingDays = 56;
const fixtureAsset = 'packages/bike_fixture/observations.csv';

class Observation {
  const Observation(this.day, this.weekend, this.casual, this.registered);
  final int day, weekend, casual, registered;
  int get total => casual + registered;
  DateTime get date => DateTime.utc(2024, 1, 1 + day);
  String get dateLabel => date.toIso8601String().substring(0, 10);
  List<double> features(Inputs inputs) => [
    1,
    weekend.toDouble(),
    if (inputs.casual) casual.toDouble(),
    if (inputs.registered) registered.toDouble(),
  ];
}

List<Observation> readFixture(String csv) => List.unmodifiable(
  csv.trim().split('\n').skip(1).map((line) {
    final values = line.trim().split(',').map(int.parse).toList();
    return Observation(values[0], values[1], values[2], values[3]);
  }),
);

bool countsAvailable(int minutesAfterNine) => minutesAfterNine >= 60;
String clockLabel(int minutes) =>
    minutes == 60 ? '10:00' : '09:${minutes.toString().padLeft(2, '0')}';

class Estimate {
  const Estimate(this.row, this.value);
  final Observation row;
  final double value;
  double get error => (value - row.total).abs();
}

class Fit {
  Fit._(this.inputs, this.estimates);
  final Inputs inputs;
  final List<Estimate> estimates;
  Map<String, dynamic> toJson() => {
    'casual': inputs.casual,
    'registered': inputs.registered,
    'estimates': [
      for (final e in estimates)
        {
          'day': e.row.day,
          'weekend': e.row.weekend,
          'casual': e.row.casual,
          'registered': e.row.registered,
          'prediction': e.value,
        },
    ],
  };
  factory Fit.fromJson(Map<String, dynamic> data) => Fit._(
    (casual: data['casual'], registered: data['registered']),
    List.unmodifiable([
      for (final r in data['estimates'])
        Estimate(
          Observation(r['day'], r['weekend'], r['casual'], r['registered']),
          r['prediction'],
        ),
    ]),
  );
  double get mae =>
      estimates.fold<double>(0, (sum, e) => sum + e.error) / estimates.length;

  factory Fit.calculate(List<Observation> rows, Inputs inputs) {
    final train = rows.take(trainingDays);
    final x = Matrix.fromRows(DataType.float64, [
      for (final r in train) r.features(inputs),
    ]);
    final y = Matrix.fromRows(DataType.float64, [
      for (final r in train) [r.total.toDouble()],
    ]);
    final coefficients = x.qr.solve(y);
    double predict(Observation row) {
      final values = row.features(inputs);
      var sum = 0.0;
      for (var j = 0; j < values.length; j++) {
        sum += values[j] * coefficients.getUnchecked(j, 0);
      }
      return sum;
    }

    return Fit._(
      inputs,
      List.unmodifiable([
        for (final r in rows.skip(trainingDays)) Estimate(r, predict(r)),
      ]),
    );
  }
}
