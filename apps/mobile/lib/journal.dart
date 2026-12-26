import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'experiment.dart';

enum LessonStep { opening, inspect, predict, configure, compare, evidence }

const checkpoint = 'bike-demand/local-v1/forecast-12m34s';
typedef Json = Map<String, dynamic>;

class Revision {
  const Revision(
    this.id,
    this.parent,
    this.inputs,
    this.prediction,
    this.reason,
    this.createdAt,
  );
  final int id;
  final int? parent;
  final Inputs inputs;
  final String? prediction;
  final String reason, createdAt;
  Json toJson() => {
    'id': id,
    'parent': parent,
    'casual': inputs.casual,
    'registered': inputs.registered,
    'prediction': prediction,
    'reason': reason,
    'createdAt': createdAt,
    'checkpoint': checkpoint,
  };
  factory Revision.read(Json data) {
    if (data['checkpoint'] != checkpoint) {
      throw const FormatException('Unknown checkpoint');
    }
    return Revision(
      data['id'],
      data['parent'],
      (casual: data['casual'], registered: data['registered']),
      data['prediction'],
      data['reason'],
      data['createdAt'],
    );
  }
}

class LocalResult {
  const LocalResult(this.original, this.variation, this.createdAt);
  final Fit original, variation;
  final String createdAt;
  Json toJson() => {
    'original': original.toJson(),
    'variation': variation.toJson(),
    'createdAt': createdAt,
  };
  factory LocalResult.read(Json data) => LocalResult(
    Fit.fromJson(data['original']),
    Fit.fromJson(data['variation']),
    data['createdAt'],
  );
}

/// One SQLite transaction inserts any new immutable records and advances the cursor.
class JournalWrite {
  JournalWrite(
    this.branch,
    this.version,
    Json session,
    this.revision,
    this.result,
    this.head,
  ) : session = jsonEncode(session);
  final String branch, session;
  final String operation = const Uuid().v4();
  final int version;
  final Revision? revision;
  final LocalResult? result;
  final int? head;
}

class Journal extends ChangeNotifier {
  Journal({this.persist, String? branch})
    : branch = branch ?? const Uuid().v4();
  final Future<void> Function(JournalWrite)? persist;
  final String branch;
  final _revisions = <int, Revision>{};
  final _results = <int, LocalResult>{};
  final _explanations = <String, String>{};
  final _limits = <String, String>{};
  final _pending = Queue<JournalWrite>();
  Future<void>? _draining;
  Object? saveError;
  bool get saving => _pending.isNotEmpty;
  int _version = 0;
  LessonStep step = LessonStep.opening;
  int minute = 60, sample = 0;
  int? head;
  String? prediction;
  String reason = '';
  Iterable<Revision> get history => _revisions.values;
  Revision? get current => _revisions[head];
  Inputs get inputs => current?.inputs ?? original;
  LocalResult? get result => _results[head];
  LocalResult? resultFor(int id) => _results[id];
  String get explanation => _explanations['$head'] ?? '';
  String get limitations => _limits['$head'] ?? '';

  void restore({
    required int version,
    required Json session,
    required Iterable<Revision> revisions,
    required Map<int, LocalResult> results,
  }) {
    _version = version;
    _revisions.addEntries(revisions.map((r) => MapEntry(r.id, r)));
    _results.addAll(results);
    step = LessonStep.values.byName(session['step']);
    minute = session['minute'];
    sample = session['sample'];
    head = session['head'];
    prediction = session['prediction'];
    reason = session['reason'];
    _explanations.addAll(Map<String, String>.from(session['explanations']));
    _limits.addAll(Map<String, String>.from(session['limitations']));
    if (head != null && current == null ||
        (step == LessonStep.compare || step == LessonStep.evidence) &&
            result == null) {
      throw const FormatException('Incomplete experiment');
    }
  }

  void _changed({Revision? revision, LocalResult? run}) {
    final write = JournalWrite(
      branch,
      ++_version,
      {
        'step': step.name,
        'minute': minute,
        'sample': sample,
        'head': head,
        'prediction': prediction,
        'reason': reason,
        'explanations': _explanations,
        'limitations': _limits,
      },
      revision,
      run,
      head,
    );
    if (persist != null) {
      _pending.add(write);
      if (saveError == null) unawaited(flush());
    }
    notifyListeners();
  }

  Future<void> flush() =>
      _draining ??= _drain().whenComplete(() => _draining = null);
  Future<void> _drain() async {
    saveError = null;
    try {
      while (_pending.isNotEmpty) {
        await persist!(_pending.first);
        _pending.removeFirst();
      }
    } catch (error) {
      saveError = error;
    }
    notifyListeners();
  }

  void navigate(LessonStep next) {
    step = next;
    _changed();
  }

  void setClock(int value) {
    if (minute == value) return;
    minute = value;
    _changed();
  }

  void selectSample(int value) {
    if (sample == value) return;
    sample = value;
    _changed();
  }

  void guess(String choice) {
    prediction = choice;
    _changed();
  }

  void writeReason(String value) {
    reason = value;
    _changed();
  }

  void writeExplanation(String value) {
    _explanations['$head'] = value;
    _changed();
  }

  void writeLimits(String value) {
    _limits['$head'] = value;
    _changed();
  }

  void _append(Inputs inputs) {
    final revision = Revision(
      _revisions.length + 1,
      head,
      inputs,
      prediction,
      reason,
      DateTime.now().toUtc().toIso8601String(),
    );
    _revisions[revision.id] = revision;
    head = revision.id;
    _changed(revision: revision);
  }

  void keepPrediction({bool skip = false}) {
    if (skip) {
      prediction = null;
      reason = '';
    }
    step = LessonStep.configure;
    if (current == null ||
        prediction != current!.prediction ||
        reason != current!.reason) {
      _append(inputs);
    } else {
      _changed();
    }
  }

  void edit(Inputs next) {
    if (next != inputs) _append(next);
  }

  void undo() {
    final parent = current?.parent;
    if (parent != null) reopen(parent, configure: true);
  }

  void reopen(int id, {bool configure = false}) {
    final revision = _revisions[id]!;
    head = id;
    prediction = revision.prediction;
    reason = revision.reason;
    step = configure || result == null
        ? LessonStep.configure
        : LessonStep.compare;
    _changed();
  }

  void run(List<Observation> rows) {
    final id = head!;
    step = LessonStep.compare;
    if (_results.containsKey(id)) {
      _changed();
      return;
    }
    final run = LocalResult(
      Fit.calculate(rows, original),
      Fit.calculate(rows, inputs),
      DateTime.now().toUtc().toIso8601String(),
    );
    _results[id] = run;
    _changed(run: run);
  }
}
