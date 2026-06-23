import 'dart:math' as math;
import 'package:flutter/material.dart';

class PerfumeBottleWidget extends StatelessWidget {
  final double height;
  const PerfumeBottleWidget({super.key, this.height = 200});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * 0.72,
      height: height,
      child: CustomPaint(painter: _CrystalBottlePainter()),
    );
  }
}

class _CrystalBottlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ═══════════════════════════════════════
    // 1. БРИЛЛИАНТОВАЯ КРЫШКА (diamond cap)
    // ═══════════════════════════════════════
    final capCenterX = w * 0.5;
    final capCenterY = h * 0.09;
    final capR = w * 0.22;

    // Грани крышки (восьмиугольник-бриллиант)
    final capPath = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45 - 22.5) * 3.14159 / 180;
      final r = i % 2 == 0 ? capR : capR * 0.78;
      final x = capCenterX + r * 0.95 * _cos(angle);
      final y = capCenterY + r * 0.55 * _sin(angle);
      if (i == 0) {
        capPath.moveTo(x, y);
      } else {
        capPath.lineTo(x, y);
      }
    }
    capPath.close();

    // Заливка крышки — фиолетовый кристалл
    final capGrad = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 1.0,
        colors: const [
          Color(0xFFE0AAFF),
          Color(0xFF9D4EDD),
          Color(0xFF5A189A),
          Color(0xFF3C096C),
        ],
      ).createShader(Rect.fromCenter(
          center: Offset(capCenterX, capCenterY),
          width: capR * 2,
          height: capR * 1.2));
    canvas.drawPath(capPath, capGrad);

    // Блики на крышке
    _drawFacets(canvas, capCenterX, capCenterY, capR, 0.55);

    // Обводка крышки
    canvas.drawPath(
      capPath,
      Paint()
        ..color = const Color(0xFFE9C46A).withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // ═══════════════════════════════════════
    // 2. ЗОЛОТОЙ ВОРОТНИК (gold collar)
    // ═══════════════════════════════════════
    final collarTop = h * 0.17;
    final collarH = h * 0.055;
    final collarRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.32, collarTop, w * 0.36, collarH),
      const Radius.circular(3),
    );
    final collarPaint = Paint()
      ..shader = LinearGradient(
        colors: const [
          Color(0xFFFFD700),
          Color(0xFFE9C46A),
          Color(0xFFB7860B),
          Color(0xFFE9C46A),
          Color(0xFFFFD700),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.32, collarTop, w * 0.36, collarH));
    canvas.drawRRect(collarRect, collarPaint);

    // Горлышко
    final neckPaint = Paint()
      ..shader = LinearGradient(
        colors: const [Color(0xFF7B2FBE), Color(0xFF9D4EDD)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(
          Rect.fromLTWH(w * 0.38, h * 0.225, w * 0.24, h * 0.04));
    canvas.drawRect(
      Rect.fromLTWH(w * 0.38, h * 0.225, w * 0.24, h * 0.04),
      neckPaint,
    );

    // ═══════════════════════════════════════
    // 3. КОРПУС ФЛАКОНА (кристальный, широкий)
    // ═══════════════════════════════════════
    final bodyTop = h * 0.265;
    final bodyH = h * 0.70;

    // Форма корпуса — трапеция с закруглёнными углами
    final bodyPath = Path();
    bodyPath.moveTo(w * 0.14, bodyTop + h * 0.06);
    bodyPath.quadraticBezierTo(w * 0.08, bodyTop, w * 0.18, bodyTop);
    bodyPath.lineTo(w * 0.82, bodyTop);
    bodyPath.quadraticBezierTo(w * 0.92, bodyTop, w * 0.86, bodyTop + h * 0.06);
    bodyPath.lineTo(w * 0.92, bodyTop + bodyH - h * 0.05);
    bodyPath.quadraticBezierTo(
        w * 0.92, bodyTop + bodyH, w * 0.82, bodyTop + bodyH);
    bodyPath.lineTo(w * 0.18, bodyTop + bodyH);
    bodyPath.quadraticBezierTo(
        w * 0.08, bodyTop + bodyH, w * 0.08, bodyTop + bodyH - h * 0.05);
    bodyPath.close();

    // Основная заливка — фиолетовый градиент
    final bodyGrad = Paint()
      ..shader = LinearGradient(
        colors: const [
          Color(0xFFD0A9F5),
          Color(0xFF9D4EDD),
          Color(0xFF7B2FBE),
          Color(0xFF5A189A),
          Color(0xFF3C096C),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.08, bodyTop, w * 0.84, bodyH));
    canvas.drawPath(bodyPath, bodyGrad);

    // ═══════════════════════════════════════
    // 4. КРИСТАЛЬНЫЕ ГРАНИ (facets overlay)
    // ═══════════════════════════════════════

    // Левый верхний блик (крупный)
    final facet1 = Path()
      ..moveTo(w * 0.10, bodyTop + h * 0.04)
      ..lineTo(w * 0.30, bodyTop + h * 0.01)
      ..lineTo(w * 0.28, bodyTop + h * 0.18)
      ..lineTo(w * 0.09, bodyTop + h * 0.20)
      ..close();
    canvas.drawPath(
      facet1,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // Правый верхний блик
    final facet2 = Path()
      ..moveTo(w * 0.72, bodyTop + h * 0.01)
      ..lineTo(w * 0.91, bodyTop + h * 0.04)
      ..lineTo(w * 0.90, bodyTop + h * 0.22)
      ..lineTo(w * 0.71, bodyTop + h * 0.19)
      ..close();
    canvas.drawPath(
      facet2,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    // Центральный вертикальный блик
    final facet3 = Path()
      ..moveTo(w * 0.46, bodyTop + h * 0.01)
      ..lineTo(w * 0.54, bodyTop + h * 0.01)
      ..lineTo(w * 0.56, bodyTop + h * 0.35)
      ..lineTo(w * 0.44, bodyTop + h * 0.35)
      ..close();
    canvas.drawPath(
      facet3,
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );

    // Левый вертикальный блик — узкий
    final blikLeft = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = w * 0.025
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.16, bodyTop + h * 0.06),
      Offset(w * 0.14, bodyTop + bodyH - h * 0.08),
      blikLeft,
    );

    // ═══════════════════════════════════════
    // 5. БЛЁСТКИ (glitter effect)
    // ═══════════════════════════════════════
    final glitterPositions = [
      [0.20, 0.28], [0.75, 0.32], [0.35, 0.55], [0.65, 0.48],
      [0.12, 0.50], [0.88, 0.60], [0.50, 0.70], [0.25, 0.75],
      [0.80, 0.78], [0.40, 0.40], [0.60, 0.35], [0.15, 0.65],
    ];
    for (final pos in glitterPositions) {
      final gx = w * pos[0];
      final gy = bodyTop + bodyH * (pos[1] - 0.265) * 1.5;
      if (gy > bodyTop && gy < bodyTop + bodyH) {
        // Звёздочка (крестик)
        canvas.drawLine(
          Offset(gx - w * 0.018, gy),
          Offset(gx + w * 0.018, gy),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.7)
            ..strokeWidth = 1.0,
        );
        canvas.drawLine(
          Offset(gx, gy - w * 0.018),
          Offset(gx, gy + w * 0.018),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.7)
            ..strokeWidth = 1.0,
        );
      }
    }

    // ═══════════════════════════════════════
    // 6. ЭТИКЕТКА (белая, по центру)
    // ═══════════════════════════════════════
    final labelTop = bodyTop + bodyH * 0.30;
    final labelH = bodyH * 0.32;
    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, labelTop, w * 0.64, labelH),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      labelRect,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );

    // Золотая рамка этикетки
    canvas.drawRRect(
      labelRect,
      Paint()
        ..color = const Color(0xFFE9C46A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Текст "ÉLIMA" на этикетке (имитация)
    _drawLabel(canvas, w * 0.50, labelTop + labelH * 0.32, w, 'PARFUM');
    _drawLabel(canvas, w * 0.50, labelTop + labelH * 0.62, w, 'LUXE');

    // ═══════════════════════════════════════
    // 7. ОБВОДКА КОРПУСА
    // ═══════════════════════════════════════
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFFE9C46A).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // ═══════════════════════════════════════
    // 8. ОТРАЖЕНИЕ СНИЗУ
    // ═══════════════════════════════════════
    final reflectPath = Path()
      ..moveTo(w * 0.20, bodyTop + bodyH)
      ..lineTo(w * 0.80, bodyTop + bodyH)
      ..lineTo(w * 0.70, bodyTop + bodyH + h * 0.04)
      ..lineTo(w * 0.30, bodyTop + bodyH + h * 0.04)
      ..close();
    canvas.drawPath(
      reflectPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF9D4EDD).withValues(alpha: 0.35),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(
          w * 0.20, bodyTop + bodyH, w * 0.60, h * 0.04,
        )),
    );
  }

  void _drawFacets(Canvas canvas, double cx, double cy, double r, double ry) {
    for (int i = 0; i < 8; i++) {
      final a1 = (i * 45 - 22.5) * 3.14159 / 180;
      final a2 = ((i + 1) * 45 - 22.5) * 3.14159 / 180;
      final am = (i * 45) * 3.14159 / 180;
      if (i % 3 == 0) {
        final path = Path()
          ..moveTo(cx, cy)
          ..lineTo(
            cx + r * 0.95 * _cos(a1),
            cy + r * ry * _sin(a1),
          )
          ..lineTo(
            cx + r * _cos(am),
            cy + r * ry * _sin(am),
          )
          ..lineTo(
            cx + r * 0.95 * _cos(a2),
            cy + r * ry * _sin(a2),
          )
          ..close();
        canvas.drawPath(
          path,
          Paint()..color = Colors.white.withValues(alpha: 0.15),
        );
      }
    }
  }

  void _drawLabel(Canvas canvas, double cx, double y, double w, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFF5A189A),
          fontSize: w * 0.10,
          fontWeight: FontWeight.bold,
          letterSpacing: w * 0.015,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, y - tp.height / 2));
  }

  double _cos(double angle) => math.cos(angle);
  double _sin(double angle) => math.sin(angle);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
