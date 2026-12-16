import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class HeroIllustration extends StatelessWidget {
  const HeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LogisticsIllustrationPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _LogisticsIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 200);

    final base = Paint()..color = const Color(0xFFEEF0E8);
    canvas.drawOval(const Rect.fromLTWH(14, 25, 330, 160), base);

    final routePaint = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final route = Path()
      ..moveTo(30, 157)
      ..cubicTo(65, 122, 76, 182, 115, 150)
      ..cubicTo(147, 124, 166, 176, 203, 147)
      ..cubicTo(231, 126, 249, 146, 278, 159);
    for (final metric in route.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 4).clamp(0, metric.length)),
          routePaint,
        );
        distance += 9;
      }
    }

    final warehouseSide = Path()
      ..moveTo(36, 70)
      ..lineTo(84, 48)
      ..lineTo(84, 130)
      ..lineTo(36, 150)
      ..close();
    canvas.drawPath(warehouseSide, Paint()..color = const Color(0xFFD7DCCF));

    final warehouseFront = Path()
      ..moveTo(84, 48)
      ..lineTo(148, 68)
      ..lineTo(148, 144)
      ..lineTo(84, 130)
      ..close();
    canvas.drawPath(warehouseFront, Paint()..color = const Color(0xFFE5E7DB));

    final roof = Path()
      ..moveTo(36, 70)
      ..lineTo(91, 38)
      ..lineTo(163, 59)
      ..lineTo(148, 68)
      ..lineTo(84, 48)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFB8C5B7));

    final door = Paint()..color = const Color(0xFF8A9B8B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(103, 91, 31, 48),
        const Radius.circular(3),
      ),
      door,
    );
    canvas.drawLine(
      const Offset(118, 94),
      const Offset(118, 138),
      Paint()
        ..color = AppColors.surface.withValues(alpha: 0.6)
        ..strokeWidth = 1.5,
    );

    _drawBox(canvas, const Rect.fromLTWH(45, 122, 22, 21));
    _drawBox(canvas, const Rect.fromLTWH(61, 110, 22, 23));
    _drawBox(canvas, const Rect.fromLTWH(69, 132, 20, 17));

    final truckShadow = Paint()..color = const Color(0x18344136);
    canvas.drawOval(const Rect.fromLTWH(115, 151, 156, 20), truckShadow);

    final cargo = RRect.fromRectAndRadius(
      const Rect.fromLTWH(123, 94, 103, 53),
      const Radius.circular(8),
    );
    canvas.drawRRect(cargo, Paint()..color = const Color(0xFF7F9D8F));
    canvas.drawRRect(
      cargo,
      Paint()
        ..color = AppColors.surface.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      const Offset(132, 106),
      const Offset(216, 106),
      Paint()
        ..color = AppColors.surface.withValues(alpha: 0.65)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      const Offset(132, 113),
      const Offset(201, 113),
      Paint()
        ..color = AppColors.surface.withValues(alpha: 0.45)
        ..strokeWidth = 2,
    );

    final cabin = Path()
      ..moveTo(226, 108)
      ..lineTo(244, 98)
      ..quadraticBezierTo(250, 96, 255, 104)
      ..lineTo(269, 119)
      ..lineTo(269, 145)
      ..lineTo(226, 145)
      ..close();
    canvas.drawPath(cabin, Paint()..color = AppColors.sage);

    final window = Path()
      ..moveTo(238, 105)
      ..lineTo(247, 101)
      ..quadraticBezierTo(250, 101, 253, 106)
      ..lineTo(261, 117)
      ..lineTo(238, 117)
      ..close();
    canvas.drawPath(window, Paint()..color = const Color(0xFFDDE7DF));

    final wheelPaint = Paint()..color = AppColors.ink;
    canvas.drawCircle(const Offset(151, 147), 12, wheelPaint);
    canvas.drawCircle(
      const Offset(151, 147),
      5,
      Paint()..color = AppColors.soft,
    );
    canvas.drawCircle(const Offset(245, 147), 12, wheelPaint);
    canvas.drawCircle(
      const Offset(245, 147),
      5,
      Paint()..color = AppColors.soft,
    );

    final phone = RRect.fromRectAndRadius(
      const Rect.fromLTWH(286, 100, 34, 57),
      const Radius.circular(7),
    );
    canvas.drawRRect(phone, Paint()..color = AppColors.deep);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(290, 106, 26, 43),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFF7F8F1),
    );
    canvas.drawLine(
      const Offset(293, 137),
      const Offset(310, 119),
      Paint()
        ..color = AppColors.sage
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      const Offset(304, 125),
      4,
      Paint()..color = AppColors.vehicle,
    );

    final pin = Path()
      ..moveTo(302, 34)
      ..cubicTo(289, 34, 283, 44, 283, 53)
      ..cubicTo(283, 66, 302, 83, 302, 83)
      ..cubicTo(302, 83, 321, 66, 321, 53)
      ..cubicTo(321, 44, 315, 34, 302, 34)
      ..close();
    canvas.drawShadow(pin, const Color(0x3348584E), 4, false);
    canvas.drawPath(pin, Paint()..color = AppColors.deep);
    canvas.drawCircle(
      const Offset(302, 53),
      6,
      Paint()..color = AppColors.surface,
    );

    final bubble = RRect.fromRectAndRadius(
      const Rect.fromLTWH(235, 31, 37, 25),
      const Radius.circular(9),
    );
    canvas.drawRRect(bubble, Paint()..color = AppColors.surface);
    canvas.drawRRect(
      bubble,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (var index = 0; index < 3; index++) {
      canvas.drawCircle(
        Offset(246 + index * 8, 43),
        2,
        Paint()..color = AppColors.sage,
      );
    }

    canvas.restore();
  }

  void _drawBox(Canvas canvas, Rect rect) {
    final boxPaint = Paint()..color = const Color(0xFFC79663);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      boxPaint,
    );
    canvas.drawLine(
      Offset(rect.center.dx, rect.top + 2),
      Offset(rect.center.dx, rect.bottom - 2),
      Paint()
        ..color = const Color(0xFFE0B583)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _LogisticsIllustrationPainter oldDelegate) =>
      false;
}
