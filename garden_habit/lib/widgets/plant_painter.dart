import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

/// Draws a potted plant whose shape reflects growth stage and vitality.
/// Low vitality turns leaves brown and makes them droop.
class PlantPainter extends CustomPainter {
  const PlantPainter({
    required this.stage,
    required this.vitality,
    required this.accent,
    this.growth = 1,
    this.sway = 0,
  });

  final GrowthStage stage;

  /// 0 = wilted, 1 = thriving.
  final double vitality;
  final Color accent;

  /// 0..1, animates the plant rising out of the soil.
  final double growth;

  /// -1..1, a gentle wind offset.
  final double sway;

  static const _healthyLeaf = Color(0xFF43A047);
  static const _wiltedLeaf = Color(0xFF9C7A3C);
  static const _soil = Color(0xFF4E342E);
  static const _pot = Color(0xFFB5652B);
  static const _potRim = Color(0xFFCB7A45);
  static const _petalCenter = Color(0xFFFFD54F);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final soilY = h * 0.72;
    final wilt = (1 - vitality).clamp(0.0, 1.0);

    _paintPot(canvas, size);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, soilY), width: w * 0.42, height: h * 0.06),
      Paint()..color = _soil,
    );

    if (stage == GrowthStage.seed) {
      _paintSeed(canvas, Offset(cx, soilY - h * 0.02), growth);
      return;
    }

    final stageFactor = (stage.index + 1) / GrowthStage.values.length;
    final maxHeight = h * (0.25 + 0.4 * stageFactor);
    final height = maxHeight * Curves.easeOutCubic.transform(growth);

    final base = Offset(cx, soilY);
    final lean = sway * w * 0.04 + wilt * w * 0.12;
    final top = Offset(cx + lean, soilY - height);
    final c1 = Offset(cx + sway * w * 0.02, soilY - height * 0.35);
    final c2 = Offset(cx + lean * 0.6, soilY - height * 0.7);

    final stemColor = Color.lerp(_healthyLeaf, _wiltedLeaf, wilt)!;
    final stem = Path()
      ..moveTo(base.dx, base.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, top.dx, top.dy);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.028
        ..strokeCap = StrokeCap.round
        ..color = stemColor,
    );

    final leafCount = (stage.index * 2 + 1).clamp(1, 9);
    final leafLength = w * (0.12 + 0.05 * stageFactor) * growth * (1 - wilt * 0.25);
    for (var i = 0; i < leafCount; i++) {
      final t = 0.3 + 0.65 * (i / leafCount);
      final point = _cubicPoint(base, c1, c2, top, t);
      final right = i.isOdd;
      // Healthy leaves point upward; wilted leaves droop toward the soil.
      final healthy = right ? -0.6 : math.pi + 0.6;
      final drooped = right ? 0.9 : math.pi - 0.9;
      final angle = healthy + (drooped - healthy) * wilt + sway * 0.12;
      _paintLeaf(canvas, point, angle, leafLength, stemColor);
    }

    if (stage == GrowthStage.blooming && vitality > 0.3) {
      _paintFlower(canvas, top, w * 0.06 * growth);
    }
  }

  void _paintPot(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = h * 0.72;
    final bottom = h * 0.97;

    final body = Path()
      ..moveTo(w * 0.26, top)
      ..lineTo(w * 0.74, top)
      ..lineTo(w * 0.66, bottom)
      ..lineTo(w * 0.34, bottom)
      ..close();
    canvas.drawPath(body, Paint()..color = _pot);

    final rim = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.24, top - h * 0.03, w * 0.76, top + h * 0.02),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(rim, Paint()..color = _potRim);
  }

  void _paintSeed(Canvas canvas, Offset at, double growth) {
    final size = 10 + 6 * growth;
    canvas.drawOval(
      Rect.fromCenter(center: at, width: size * 1.4, height: size),
      Paint()..color = const Color(0xFF8D6E63),
    );
  }

  void _paintLeaf(Canvas canvas, Offset origin, double angle, double length, Color color) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.5, -length * 0.35, length, 0)
      ..quadraticBezierTo(length * 0.5, length * 0.35, 0, 0)
      ..close();
    canvas.drawPath(leaf, Paint()..color = color);
    canvas.restore();
  }

  void _paintFlower(Canvas canvas, Offset center, double radius) {
    final petal = Paint()..color = accent;
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      final offset = Offset(math.cos(a), math.sin(a)) * radius;
      canvas.drawCircle(center + offset, radius * 0.7, petal);
    }
    canvas.drawCircle(center, radius * 0.6, Paint()..color = _petalCenter);
  }

  Offset _cubicPoint(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final mt = 1 - t;
    final a = mt * mt * mt;
    final b = 3 * mt * mt * t;
    final c = 3 * mt * t * t;
    final d = t * t * t;
    return Offset(
      a * p0.dx + b * p1.dx + c * p2.dx + d * p3.dx,
      a * p0.dy + b * p1.dy + c * p2.dy + d * p3.dy,
    );
  }

  @override
  bool shouldRepaint(covariant PlantPainter old) {
    return old.stage != stage ||
        old.vitality != vitality ||
        old.growth != growth ||
        old.sway != sway ||
        old.accent != accent;
  }
}
