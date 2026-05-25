// lib/widgets/resistor_view.dart

import 'package:flutter/material.dart';

class ResistorView extends StatefulWidget {
  final List<Color> bands; // 4 o 5 colores
  final bool fiveBand;

  const ResistorView({
    super.key,
    required this.bands,
    this.fiveBand = false,
  });

  @override
  State<ResistorView> createState() => _ResistorViewState();
}

class _ResistorViewState extends State<ResistorView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late List<Color> _oldBands;

  @override
  void initState() {
    super.initState();
    _oldBands = List.from(widget.bands);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ResistorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listsEqual(oldWidget.bands, widget.bands)) {
      _oldBands = List.from(oldWidget.bands);
      _controller.forward(from: 0);
    }
  }

  bool _listsEqual(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 110,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          return CustomPaint(
            painter: _ResistorPainter(
              oldBands: _oldBands,
              newBands: widget.bands,
              t: _animation.value,
              fiveBand: widget.fiveBand,
            ),
          );
        },
      ),
    );
  }
}

class _ResistorPainter extends CustomPainter {
  final List<Color> oldBands;
  final List<Color> newBands;
  final double t;
  final bool fiveBand;

  _ResistorPainter({
    required this.oldBands,
    required this.newBands,
    required this.t,
    required this.fiveBand,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double bodyW = size.width * 0.58;
    final double bodyH = 44.0;
    final double bodyLeft = cx - bodyW / 2;
    final double bodyRight = cx + bodyW / 2;

    // ── Cables ──────────────────────────────────────────────────────────────────
    final leadPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Sombra del cable
    final leadShadow = Paint()
      ..color = Colors.black45
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawLine(Offset(0, cy), Offset(bodyLeft, cy), leadShadow);
    canvas.drawLine(Offset(bodyRight, cy), Offset(size.width, cy), leadShadow);
    canvas.drawLine(Offset(0, cy), Offset(bodyLeft, cy), leadPaint);
    canvas.drawLine(Offset(bodyRight, cy), Offset(size.width, cy), leadPaint);

    // ── Sombra del cuerpo ────────────────────────────────────────────────────────
    final shadowPaint = Paint()
      ..color = Colors.black54
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final shadowRect = Rect.fromCenter(
      center: Offset(cx, cy + 4),
      width: bodyW,
      height: bodyH,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, const Radius.circular(22)),
      shadowPaint,
    );

    // ── Cuerpo principal ─────────────────────────────────────────────────────────
    // Gradiente beige/crema para dar volumen
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: bodyW,
      height: bodyH,
    );
    final bodyRRect =
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(22));

    final bodyGrad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFD4A96A),
          const Color(0xFFB8864E),
          const Color(0xFF8B5E2F),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(bodyRect);

    canvas.drawRRect(bodyRRect, bodyGrad);

    // Highlight superior
    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.25),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(bodyLeft, cy - bodyH / 2, bodyW, bodyH / 2));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bodyLeft, cy - bodyH / 2, bodyW, bodyH / 2),
        const Radius.circular(22),
      ),
      highlightPaint,
    );

    // ── Clip para que las bandas no salgan del cuerpo ────────────────────────────
    canvas.save();
    canvas.clipRRect(bodyRRect);

    // ── Bandas animadas ──────────────────────────────────────────────────────────
    final int count = fiveBand ? 5 : 4;

    // Posiciones relativas dentro del cuerpo (0..1 del ancho del cuerpo)
    // Agrupadas hacia la izquierda/centro, tolerancia separada a la derecha
    final List<double> positions4 = [0.20, 0.34, 0.48, 0.75];
    final List<double> positions5 = [0.15, 0.28, 0.41, 0.56, 0.78];
    final List<double> positions = fiveBand ? positions5 : positions4;

    // Ancho de cada banda en píxeles
    final double bandW = fiveBand ? 9.0 : 10.0;

    for (int i = 0; i < count; i++) {
      final Color oldC = i < oldBands.length ? oldBands[i] : Colors.transparent;
      final Color newC = i < newBands.length ? newBands[i] : Colors.transparent;
      final Color color = Color.lerp(oldC, newC, t)!;

      final double bx = bodyLeft + bodyW * positions[i];

      // Sombra de la banda
      final bandShadow = Paint()
        ..color = Colors.black38
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(bx + 1, cy + 1),
          width: bandW,
          height: bodyH,
        ),
        bandShadow,
      );

      // Banda con gradiente de volumen
      final bandRect = Rect.fromCenter(
        center: Offset(bx, cy),
        width: bandW,
        height: bodyH,
      );

      final bandPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(color, Colors.white, 0.3)!,
            color,
            Color.lerp(color, Colors.black, 0.35)!,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(bandRect);

      canvas.drawRect(bandRect, bandPaint);
    }

    canvas.restore();

    // ── Contorno del cuerpo ──────────────────────────────────────────────────────
    final borderPaint = Paint()
      ..color = Colors.black45
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(bodyRRect, borderPaint);

    // ── Terminales metálicos (caps) ──────────────────────────────────────────────
    _drawCap(canvas, bodyLeft, cy, bodyH, isLeft: true);
    _drawCap(canvas, bodyRight, cy, bodyH, isLeft: false);
  }

  void _drawCap(
      Canvas canvas, double x, double cy, double bodyH, {required bool isLeft}) {
    final double capW = 10.0;
    final double capH = bodyH * 0.72;

    final capRect = isLeft
        ? Rect.fromLTWH(x - capW, cy - capH / 2, capW, capH)
        : Rect.fromLTWH(x, cy - capH / 2, capW, capH);

    final capGrad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFCFD8DC),
          const Color(0xFF90A4AE),
          const Color(0xFF546E7A),
        ],
      ).createShader(capRect);

    canvas.drawRect(capRect, capGrad);

    final capBorder = Paint()
      ..color = Colors.black26
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawRect(capRect, capBorder);
  }

  @override
  bool shouldRepaint(covariant _ResistorPainter old) =>
      old.t != t ||
      !_eq(old.oldBands, oldBands) ||
      !_eq(old.newBands, newBands) ||
      old.fiveBand != fiveBand;

  bool _eq(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}