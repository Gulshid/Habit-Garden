import 'package:flutter/material.dart';

/// Vertical bars, one per day, each showing a 0..1 completion rate.
/// [progress] (0..1) animates the bars growing in on first paint.
class RateChart extends StatelessWidget {
  const RateChart({
    super.key,
    required this.rates,
    required this.color,
    required this.gridColor,
    required this.labelStyle,
    this.progress = 1,
  });

  final List<double> rates;
  final Color color;
  final Color gridColor;
  final TextStyle labelStyle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RateChartPainter(
        rates: rates,
        color: color,
        gridColor: gridColor,
        labelStyle: labelStyle,
        progress: progress,
        textDirection: Directionality.of(context),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _RateChartPainter extends CustomPainter {
  _RateChartPainter({
    required this.rates,
    required this.color,
    required this.gridColor,
    required this.labelStyle,
    required this.progress,
    required this.textDirection,
  });

  final List<double> rates;
  final Color color;
  final Color gridColor;
  final TextStyle labelStyle;
  final double progress;
  final TextDirection textDirection;

  static const _axisWidth = 36.0;
  static const _labelHeight = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (rates.isEmpty) return;

    final plot = Rect.fromLTWH(
      _axisWidth,
      4,
      size.width - _axisWidth,
      size.height - _labelHeight - 4,
    );

    _paintGrid(canvas, plot);

    final slot = plot.width / rates.length;
    final barWidth = slot * 0.6;
    final barPaint = Paint()..color = color;

    for (var i = 0; i < rates.length; i++) {
      final rate = rates[i].clamp(0.0, 1.0);
      final height = plot.height * rate * progress;
      if (height <= 0) continue;
      final x = plot.left + slot * i + (slot - barWidth) / 2;
      final bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, plot.bottom - height, barWidth, height),
        const Radius.circular(3),
      );
      canvas.drawRRect(bar, barPaint);
    }

    _paintLabel(canvas, Offset(plot.left, plot.bottom + 4), 'Oldest');
    _paintLabel(
      canvas,
      Offset(plot.right, plot.bottom + 4),
      'Today',
      alignRight: true,
    );
  }

  void _paintGrid(Canvas canvas, Rect plot) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final fraction in const [0.0, 0.5, 1.0]) {
      final y = plot.bottom - plot.height * fraction;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _paintLabel(
        canvas,
        Offset(0, y - 8),
        '${(fraction * 100).round()}%',
        maxWidth: _axisWidth - 6,
      );
    }
  }

  void _paintLabel(
    Canvas canvas,
    Offset offset,
    String text, {
    bool alignRight = false,
    double? maxWidth,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: textDirection,
      maxLines: 1,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    final dx = alignRight ? offset.dx - painter.width : offset.dx;
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  @override
  bool shouldRepaint(covariant _RateChartPainter old) {
    return old.progress != progress ||
        old.color != color ||
        old.gridColor != gridColor ||
        !identical(old.rates, rates);
  }
}
