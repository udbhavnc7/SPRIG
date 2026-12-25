import 'package:flutter/material.dart';
import 'dock.dart';
import 'experiment.dart';
import 'paper.dart';

enum _Step { opening, inspect, predict, configure, compare }

class Lesson extends StatefulWidget {
  const Lesson({required this.rows, super.key});
  final List<Observation> rows;
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  _Step step = _Step.opening;
  int minute = 60;
  int sample = 0;
  String? prediction;
  final reason = TextEditingController();
  Inputs inputs = original;
  final history = <Inputs>[];
  late final baseline = Fit.calculate(widget.rows, original);
  Fit? variation;
  final scroll = ScrollController();

  @override
  void dispose() {
    reason.dispose();
    scroll.dispose();
    super.dispose();
  }

  void go(_Step next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => step = next);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void previous() => go(_Step.values[step.index - 1]);
  void edit(Inputs next) {
    if (inputs == next) return;
    setState(() {
      history.add(inputs);
      inputs = next;
    });
  }

  void sheet(String title, List<Widget> content) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...content,
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void method() => sheet('Calculation & source', [
    const Caption('Synthetic fixture · bike / v1'),
    const SizedBox(height: 12),
    const Text(
      'Each day represents rentals from 09:00 to 10:00. Day 0 is Monday, 1 January 2024. Weekend is 1 on Saturday and Sunday.',
    ),
    const SizedBox(height: 12),
    const SelectableText(
      'casual = 14 + 21 × weekend + (13 × day mod 17)\nregistered = 75 − 43 × weekend + (7 × day mod 23)\ntotal = casual + registered',
      style: TextStyle(fontFamily: 'jetbrainsmono', fontSize: 14, height: 1.55),
    ),
    const SizedBox(height: 12),
    const Text(
      'Fit ordinary least squares with an intercept, weekend and your selected counts. QR decomposition uses the first 56 days. Evaluate both models on the next 14 days in order.',
    ),
    const SizedBox(height: 12),
    const Text(
      'Mean absolute error (MAE) averages |prediction − total| in rentals per hour. Displayed results round to two decimals after calculation.',
    ),
    const SizedBox(height: 12),
    const Text(
      'Local calculation · Unverified. This small synthetic series has no final holdout and cannot establish real-world forecast accuracy.',
    ),
  ]);
  void inspect(String field) {
    final row = widget.rows[trainingDays];
    sheet(field, [
      Caption('Historical example · ${row.dateLabel}'),
      const SizedBox(height: 12),
      Text(
        'At 10:00 the station recorded ${row.casual} casual and ${row.registered} registered rentals. Together they give the target for this hour.',
      ),
      const SizedBox(height: 12),
      Text(
        '${row.casual} + ${row.registered} = ${row.total} rentals',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      const Text(
        'Both counts accumulate during the forecast window. Using either final count at 09:00 gives the model information from its future.',
      ),
    ]);
  }

  Widget action(String label, VoidCallback? onPressed) => FilledButton(
    onPressed: onPressed,
    child: Wrap(
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [Text(label), const Icon(Icons.arrow_forward, size: 18)],
    ),
  );
  Widget heading(String title) => Semantics(
    header: true,
    child: Text(title, style: Theme.of(context).textTheme.headlineLarge),
  );
  Widget stack(List<Widget> children, {double gap = 16}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: children,
  );
  Widget strip(String left, String right) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 16,
      children: [Text(left), Caption(right)],
    ),
  );
  String get chapter => switch (step) {
    _Step.opening => 'Bike demand',
    _Step.inspect => 'Feature timing',
    _Step.predict => 'Prediction',
    _Step.configure => 'Variation',
    _Step.compare => 'Comparison',
  };
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: step == _Step.opening,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && step != _Step.opening) previous();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1088),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        if (step != _Step.opening)
                          IconButton(
                            onPressed: previous,
                            tooltip: 'Previous step',
                            icon: const Icon(Icons.arrow_back),
                          ),
                        Text(
                          'Sprig',
                          style: TextStyle(
                            fontFamily: 'fraunces',
                            fontSize: 32,
                            letterSpacing: -1.6,
                            color: colors.primary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: method,
                          tooltip: 'Calculation & source',
                          icon: const Icon(Icons.menu_book_outlined, size: 22),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final wide =
                            box.maxWidth >= 1024 &&
                            MediaQuery.textScalerOf(context).scale(16) < 24;
                        final intro = stack([
                          Caption('Machine learning   /   $chapter'),
                          heading(switch (step) {
                            _Step.opening => 'Can you predict the next hour?',
                            _Step.inspect => 'What can you know at 09:00?',
                            _Step.predict => 'Which way will error move?',
                            _Step.configure => 'Choose your inputs.',
                            _Step.compare => 'Compare the same hour.',
                          }),
                          if (step == _Step.opening || step == _Step.inspect)
                            DockFigure(minute),
                          if (step == _Step.opening || step == _Step.inspect)
                            const Caption(
                              'Forecast due at 09:00 · Rentals from 09:00 to 10:00',
                            ),
                        ]);
                        final task = switch (step) {
                          _Step.opening => opening(),
                          _Step.inspect => clock(),
                          _Step.predict => predict(),
                          _Step.configure => configure(),
                          _Step.compare => compare(),
                        };
                        return SingleChildScrollView(
                          controller: scroll,
                          padding: EdgeInsets.fromLTRB(
                            wide ? 32 : (box.maxWidth >= 600 ? 24 : 16),
                            24,
                            wide ? 32 : (box.maxWidth >= 600 ? 24 : 16),
                            32,
                          ),
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: intro),
                                    const SizedBox(width: 40),
                                    Expanded(child: task),
                                  ],
                                )
                              : Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 620,
                                    ),
                                    child: stack([intro, task], gap: 24),
                                  ),
                                ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget opening() => stack([
    const Caption('Lesson moment 12:34   /   Preview'),
    Text(
      'The instructor’s model predicts hourly rentals with a mean absolute error of '
      '${baseline.mae.toStringAsFixed(2)} rentals/hour. Rewind the data clock to see '
      'which inputs it could have known when the forecast was due.',
    ),
    action('Try the forecast', () => go(_Step.inspect)),
    const Caption('Synthetic data · Runs on this device · Unverified'),
  ]);
  Widget clock() {
    final known = countsAvailable(minute);
    final row = widget.rows[trainingDays];
    return stack([
      Text('Observation clock', style: Theme.of(context).textTheme.titleLarge),
      const Text(
        'Move back to the forecast deadline. Which inputs were available then?',
      ),
      Row(
        children: [
          IconButton(
            tooltip: 'One minute earlier',
            onPressed: minute > 0 ? () => setState(() => minute--) : null,
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: Semantics(
              label: 'Observation clock',
              child: Slider(
                value: minute.toDouble(),
                min: 0,
                max: 60,
                divisions: 60,
                label: clockLabel(minute),
                semanticFormatterCallback: (v) => clockLabel(v.round()),
                onChanged: (v) => setState(() => minute = v.round()),
              ),
            ),
          ),
          IconButton(
            tooltip: 'One minute later',
            onPressed: minute < 60 ? () => setState(() => minute++) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => setState(() => minute = 0),
            child: const Text('09:00 · Due'),
          ),
          TextButton(
            onPressed: () => setState(() => minute = 60),
            child: const Text('10:00 · End'),
          ),
        ],
      ),
      Caption('Instructor inputs · ${row.dateLabel}'),
      const Divider(),
      strip('Weekend', 'Known · ${row.weekend}'),
      for (final (name, count) in [
        ('Casual', row.casual),
        ('Registered', row.registered),
      ])
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            known ? Icons.check_circle_outline : Icons.texture,
            color: known ? null : Theme.of(context).colorScheme.tertiary,
          ),
          title: Text(name),
          subtitle: Text(known ? '$count rentals' : 'Available at 10:00'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => inspect(name),
        ),
      action('Make a prediction', () => go(_Step.predict)),
    ], gap: 8);
  }

  Widget predict() => stack([
    const Text(
      'Suppose you remove both final rider counts. Compared with the instructor’s model, will mean absolute error rise, fall or stay similar?',
    ),
    for (final choice in ['Rise', 'Fall', 'Stay similar'])
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          alignment: Alignment.centerLeft,
          backgroundColor: prediction == choice
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
        ),
        onPressed: () => setState(() => prediction = choice),
        icon: Icon(
          prediction == choice
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
        ),
        label: Semantics(selected: prediction == choice, child: Text(choice)),
      ),
    TextField(
      controller: reason,
      minLines: 1,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: 'Your reason (optional)',
        border: OutlineInputBorder(),
      ),
    ),
    action(
      'Keep prediction',
      prediction == null ? null : () => go(_Step.configure),
    ),
    TextButton(
      onPressed: () {
        setState(() {
          prediction = null;
          reason.clear();
        });
        go(_Step.configure);
      },
      child: const Text('Skip prediction'),
    ),
  ]);
  Widget configure() => stack([
    const Caption('Private variation · On this device'),
    const Text(
      'Weekend stays in the model. Choose whether to include each count recorded at 10:00.',
    ),
    for (final (name, on) in [
      ('Casual', inputs.casual),
      ('Registered', inputs.registered),
    ])
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(name),
        subtitle: const Text('Available at 10:00'),
        value: on,
        onChanged: (v) => edit(
          name == 'Casual'
              ? (casual: v, registered: inputs.registered)
              : (casual: inputs.casual, registered: v),
        ),
      ),
    Wrap(
      children: [
        TextButton(
          onPressed: inputs != calendarOnly ? () => edit(calendarOnly) : null,
          child: const Text('Remove both late inputs'),
        ),
        TextButton(
          onPressed: history.isEmpty
              ? null
              : () => setState(() => inputs = history.removeLast()),
          child: const Text('Undo'),
        ),
      ],
    ),
    const Divider(),
    Text(
      [
        if (!inputs.casual) 'Casual removed',
        if (!inputs.registered) 'Registered removed',
        if (inputs == original) 'Same inputs as original',
      ].join(' · '),
    ),
    const Caption(
      'Fixed split · 56 training / 14 evaluation\nModel · Linear regression with intercept',
    ),
    action('Run variation locally', () {
      variation = Fit.calculate(widget.rows, inputs);
      go(_Step.compare);
    }),
  ]);
  Widget compare() {
    final result = variation!;
    final a = baseline.estimates[sample], b = result.estimates[sample];
    final change = result.mae - baseline.mae;
    String fmt(double n) => n.toStringAsFixed(2);
    return stack([
      const Caption('Local calculation · Synthetic · Unverified'),
      Text(
        change.abs() < 1e-9
            ? 'Both fits have the same mean absolute error.'
            : 'Mean absolute error ${change > 0 ? 'rose' : 'fell'} by ${fmt(change.abs())} rentals/hour.',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      strip('Original MAE', '${fmt(baseline.mae)} rentals/hour'),
      strip('Variation MAE', '${fmt(result.mae)} rentals/hour'),
      Caption(
        'Variation − original   ${change >= 0 ? '+' : ''}${fmt(change)} rentals/hour',
      ),
      Text(
        result.inputs == calendarOnly
            ? 'Weekend is known at the deadline. The increased error reflects a forecast you could actually make.'
            : 'This variation includes final rider counts that arrive after the forecast deadline.',
      ),
      const Divider(),
      Text(
        'Matched observation',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Caption('${a.row.dateLabel} · 09:00–10:00'),
      Row(
        children: [
          IconButton(
            tooltip: 'Previous observation',
            onPressed: sample > 0 ? () => setState(() => sample--) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Semantics(
              label: 'Matched observation',
              child: Slider(
                min: 0,
                max: (result.estimates.length - 1).toDouble(),
                divisions: result.estimates.length - 1,
                value: sample.toDouble(),
                semanticFormatterCallback: (v) =>
                    result.estimates[v.round()].row.dateLabel,
                onChanged: (v) => setState(() => sample = v.round()),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next observation',
            onPressed: sample + 1 < result.estimates.length
                ? () => setState(() => sample++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      strip('Actual rentals', '${a.row.total}'),
      for (final (label, estimate) in [('Original', a), ('Variation', b)])
        strip(
          label,
          '${fmt(estimate.value)} predicted\n${fmt(estimate.error)} absolute error',
        ),
      const Divider(),
      Text(
        prediction == null
            ? 'Prediction skipped.'
            : 'Your prediction for removing both counts: $prediction.',
      ),
      if (reason.text.trim().isNotEmpty) Text(reason.text),
      const Caption(
        'These 14 synthetic hours share one evaluation split. Real station performance requires separate evidence.',
      ),
      action('Adjust inputs', () => go(_Step.configure)),
    ], gap: 10);
  }
}
