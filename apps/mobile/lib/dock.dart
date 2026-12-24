import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'experiment.dart';
import 'paper.dart';

/// A side elevation of the dock. The rider and time cursor share one clock.
class DockFigure extends StatelessWidget {
  const DockFigure(this.minutes, {super.key});
  final int minutes;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colors.primaryContainer.withValues(alpha: .52),
          Theme.of(context).scaffoldBackgroundColor,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              const Caption('Bike station'),
              Caption('Observation  ${clockLabel(minutes)}'),
            ],
          ),
          ExcludeSemantics(
            child: SizedBox(
              height: 142,
              child: CustomPaint(
                painter: _DockPainter(
                  minutes / 60,
                  colors.primary,
                  colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Caption('09:00'), Caption('10:00')],
          ),
        ],
      ),
    );
  }
}

class _DockPainter extends CustomPainter {
  _DockPainter(this.progress, this.ink, this.muted);
  final double progress;
  final Color ink, muted;
  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 330, 1.45);
    canvas.save();
    canvas.translate((size.width - 330 * s) / 2, size.height - 24 - 91 * s);
    canvas.scale(s);
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double x, double y, double xx, double yy) =>
        canvas.drawLine(Offset(x, y), Offset(xx, yy), pen);
    void bike(double x, double y, double scale, {bool rider = false}) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      for (final wheel in [0.0, 32.0]) {
        canvas.drawCircle(Offset(wheel, 0), 10, pen);
        canvas.drawCircle(
          Offset(wheel, 0),
          7.4,
          Paint()
            ..color = muted.withValues(alpha: .35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .7,
        );
      }
      line(0, 0, 11, -16);
      line(11, -16, 17, 0);
      line(17, 0, 0, 0);
      line(17, 0, 28, -16);
      line(28, -16, 11, -16);
      line(32, 0, 26, -22);
      line(26, -22, 31, -23);
      line(11, -16, 9, -20);
      line(6, -20, 13, -20);
      if (rider) {
        canvas.drawCircle(const Offset(17, -38), 3.7, pen);
        line(15, -33, 10, -23);
        line(10, -23, 20, -17);
        line(20, -17, 16, -3);
        line(15, -33, 22, -24);
        line(22, -24, 29, -22);
      }
      canvas.restore();
    }

    // A roof, two supports and three stands mark the stationary reference.
    line(10, 42, 23, 31);
    line(23, 31, 114, 31);
    line(114, 31, 105, 42);
    line(105, 42, 10, 42);
    line(18, 43, 18, 90);
    line(98, 43, 98, 90);
    for (var i = 0; i < 3; i++) {
      final x = 30.0 + 24 * i;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 69, 7, 21),
          const Radius.circular(3),
        ),
        pen,
      );
    }
    bike(32, 82, .8);
    bike(62, 82, .8);
    // Distant street frontage stays quieter than the moving observation.
    pen.color = muted.withValues(alpha: .32);
    pen.strokeWidth = .85;
    for (final (x, y, w) in [
      (131.0, 53.0, 30.0),
      (165.0, 36.0, 37.0),
      (205.0, 45.0, 29.0),
      (238.0, 59.0, 28.0),
      (270.0, 47.0, 36.0),
    ]) {
      line(x, 90, x, y);
      line(x, y, x + w, y);
      line(x + w, y, x + w, 90);
      for (double j = x + 5; j < x + w - 4; j += 8) {
        line(j, y + 6, j, y + 12);
      }
    }
    pen.color = ink;
    pen.strokeWidth = 1.6;
    bike(123 + 158 * progress, 83, .85, rider: true);
    pen.strokeWidth = .9;
    line(4, 92, 326, 92);
    canvas.restore();
    final ruler = size.height - 8;
    canvas.drawLine(Offset(1, ruler), Offset(size.width - 1, ruler), pen);
    for (var i = 0; i <= 24; i++) {
      final x = 1 + (size.width - 2) * i / 24;
      canvas.drawLine(
        Offset(x, ruler),
        Offset(x, ruler - (i % 6 == 0 ? 8 : 3)),
        pen,
      );
    }
    final x = 3 + (size.width - 6) * progress;
    canvas.drawPath(
      Path()
        ..moveTo(x - 4, ruler - 13)
        ..lineTo(x + 4, ruler - 13)
        ..lineTo(x, ruler - 7)
        ..close(),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(_DockPainter old) =>
      old.progress != progress || old.ink != ink || old.muted != muted;
}
