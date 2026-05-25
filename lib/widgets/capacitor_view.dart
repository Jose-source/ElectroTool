// lib/widgets/capacitor_view.dart

import 'package:flutter/material.dart';

enum CapacitorType { ceramic, electrolytic }

class CapacitorView extends StatefulWidget {
  final String code;        // ej: "104"
  final CapacitorType type;
  final String valueLabel;  // ej: "100 nF"

  const CapacitorView({
    super.key,
    required this.code,
    this.type = CapacitorType.ceramic,
    this.valueLabel = "",
  });

  @override
  State<CapacitorView> createState() => _CapacitorViewState();
}

class _CapacitorViewState extends State<CapacitorView>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  String _oldCode = "";

  @override
  void initState() {
    super.initState();
    _oldCode = widget.code;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(covariant CapacitorView old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code || old.valueLabel != widget.valueLabel) {
      _oldCode = old.code;
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => CustomPaint(
          painter: widget.type == CapacitorType.ceramic
              ? _CeramicPainter(
                  code: widget.code,
                  oldCode: _oldCode,
                  valueLabel: widget.valueLabel,
                  t: _anim.value,
                )
              : _ElectrolyticPainter(
                  code: widget.code,
                  oldCode: _oldCode,
                  valueLabel: widget.valueLabel,
                  t: _anim.value,
                ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// CAPACITOR CERÁMICO (disco)
// ═══════════════════════════════════════════════════════════════════════════════
class _CeramicPainter extends CustomPainter {
  final String code;
  final String oldCode;
  final String valueLabel;
  final double t;

  const _CeramicPainter({
    required this.code,
    required this.oldCode,
    required this.valueLabel,
    required this.t,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const double discR = 36.0;
    const double leadLen = 40.0;
    const double leadW = 3.5;

    // ── Cables ───────────────────────────────────────────────────────────────
    final leadPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = leadW
      ..strokeCap = StrokeCap.round;

    final leadShadow = Paint()
      ..color = Colors.black38
      ..strokeWidth = leadW + 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    // Izquierdo
    canvas.drawLine(Offset(cx - discR, cy), Offset(cx - discR - leadLen, cy), leadShadow);
    canvas.drawLine(Offset(cx - discR, cy), Offset(cx - discR - leadLen, cy), leadPaint);
    // Derecho
    canvas.drawLine(Offset(cx + discR, cy), Offset(cx + discR + leadLen, cy), leadShadow);
    canvas.drawLine(Offset(cx + discR, cy), Offset(cx + discR + leadLen, cy), leadPaint);

    // ── Sombra disco ────────────────────────────────────────────────────────
    canvas.drawCircle(
      Offset(cx, cy + 4),
      discR,
      Paint()
        ..color = Colors.black45
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // ── Cuerpo disco con gradiente ───────────────────────────────────────────
    final bodyRect = Rect.fromCircle(center: Offset(cx, cy), radius: discR);

    // Color base animado (fade entre naranja/marrón cerámico)
    final Color c1 = Color.lerp(
        const Color(0xFFD4A574), const Color(0xFFC89558), t)!;
    final Color c2 = Color.lerp(
        const Color(0xFFB8864E), const Color(0xFF8B5E2F), t)!;

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 1.1,
        colors: [c1, c2, const Color(0xFF6B4423)],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(bodyRect);

    canvas.drawCircle(Offset(cx, cy), discR, bodyPaint);

    // Highlight superior
    canvas.drawCircle(
      Offset(cx - 10, cy - 10),
      discR * 0.45,
      Paint()
        ..color = Colors.white.withOpacity(0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Borde
    canvas.drawCircle(
      Offset(cx, cy),
      discR,
      Paint()
        ..color = Colors.black38
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    // ── Código impreso ───────────────────────────────────────────────────────
    final displayCode = code.isEmpty ? "---" : code;
    _drawCenteredText(canvas, displayCode, Offset(cx, cy - 7),
        fontSize: 15, color: Colors.white.withOpacity(0.85 * t),
        fontWeight: FontWeight.w700);

    if (valueLabel.isNotEmpty) {
      _drawCenteredText(canvas, valueLabel, Offset(cx, cy + 10),
          fontSize: 9.5, color: Colors.white.withOpacity(0.55 * t));
    }
  }

  void _drawCenteredText(Canvas canvas, String text, Offset center,
      {double fontSize = 12,
      Color color = Colors.white,
      FontWeight fontWeight = FontWeight.w500}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: fontWeight,
              letterSpacing: 1.2)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CeramicPainter old) =>
      old.t != t || old.code != code || old.valueLabel != valueLabel;
}

// ═══════════════════════════════════════════════════════════════════════════════
// CAPACITOR ELECTROLÍTICO (cilindro)
// ═══════════════════════════════════════════════════════════════════════════════
class _ElectrolyticPainter extends CustomPainter {
  final String code;
  final String oldCode;
  final String valueLabel;
  final double t;

  const _ElectrolyticPainter({
    required this.code,
    required this.oldCode,
    required this.valueLabel,
    required this.t,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const double capW = 44.0;
    const double capH = 70.0;
    const double leadLen = 28.0;
    const double leadW = 3.5;

    final leadPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = leadW
      ..strokeCap = StrokeCap.round;

    // ── Pines (abajo) ────────────────────────────────────────────────────────
    // Pin positivo (izq)
    canvas.drawLine(
      Offset(cx - capW * 0.22, cy + capH / 2),
      Offset(cx - capW * 0.22, cy + capH / 2 + leadLen),
      leadPaint,
    );
    // Pin negativo (der)
    canvas.drawLine(
      Offset(cx + capW * 0.22, cy + capH / 2),
      Offset(cx + capW * 0.22, cy + capH / 2 + leadLen),
      leadPaint,
    );

    // Símbolo + en pin izquierdo
    _drawCenteredText(canvas,
        "+", Offset(cx - capW * 0.22, cy + capH / 2 + leadLen + 8),
        fontSize: 11, color: Colors.cyanAccent.withOpacity(0.8));

    // ── Sombra ───────────────────────────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 4), width: capW, height: capH),
        const Radius.circular(8),
      ),
      Paint()
        ..color = Colors.black45
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // ── Cuerpo cilindro ──────────────────────────────────────────────────────
    final bodyRect = Rect.fromCenter(
        center: Offset(cx, cy), width: capW, height: capH);
    final bodyRRect =
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(8));

    // Gradiente metálico azul/gris
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFF1A3A5C),
          const Color(0xFF1E4976),
          const Color(0xFF1565C0),
          const Color(0xFF1E4976),
          const Color(0xFF0D2744),
        ],
        stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
      ).createShader(bodyRect);

    canvas.drawRRect(bodyRRect, bodyPaint);

    // ── Franja negativa (derecha) ────────────────────────────────────────────
    const double stripeW = 14.0;
    final stripeRect = Rect.fromLTWH(
        cx + capW / 2 - stripeW, cy - capH / 2, stripeW, capH);
    final stripeRRect = RRect.fromRectAndCorners(
      stripeRect,
      topRight: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );

    canvas.save();
    canvas.clipRRect(bodyRRect);
    canvas.drawRRect(
        stripeRRect,
        Paint()
          ..color = const Color(0xFF0A1929)
          ..style = PaintingStyle.fill);

    // Símbolo − en franja
    _drawCenteredText(
      canvas,
      "−",
      Offset(cx + capW / 2 - stripeW / 2, cy),
      fontSize: 13,
      color: Colors.white54,
    );

    canvas.restore();

    // ── Highlight izquierdo ──────────────────────────────────────────────────
    canvas.save();
    canvas.clipRRect(bodyRRect);
    canvas.drawRect(
      Rect.fromLTWH(cx - capW / 2, cy - capH / 2, 6, capH),
      Paint()
        ..color = Colors.white.withOpacity(0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.restore();

    // ── Tapa superior (elipse) ────────────────────────────────────────────────
    final topRect = Rect.fromCenter(
        center: Offset(cx, cy - capH / 2), width: capW, height: 14);
    canvas.drawOval(
      topRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF4FC3F7),
            const Color(0xFF1565C0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(topRect),
    );

    // Líneas de vent (seguridad) en la tapa
    final ventPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(cx - 8, cy - capH / 2),
        Offset(cx + 8, cy - capH / 2), ventPaint);
    canvas.drawLine(Offset(cx, cy - capH / 2 - 4),
        Offset(cx, cy - capH / 2 + 4), ventPaint);

    // ── Código y valor ───────────────────────────────────────────────────────
    canvas.save();
    canvas.clipRRect(bodyRRect);

    final displayCode = code.isEmpty ? "---" : code;
    _drawCenteredText(canvas, displayCode, Offset(cx - 4, cy - 10),
        fontSize: 13,
        color: Colors.white.withOpacity(0.85 * t),
        fontWeight: FontWeight.w700);

    if (valueLabel.isNotEmpty) {
      _drawCenteredText(canvas, valueLabel, Offset(cx - 4, cy + 8),
          fontSize: 8.5, color: Colors.white.withOpacity(0.55 * t));
    }

    canvas.restore();

    // ── Borde exterior ───────────────────────────────────────────────────────
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..color = Colors.black38
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawCenteredText(Canvas canvas, String text, Offset center,
      {double fontSize = 12,
      Color color = Colors.white,
      FontWeight fontWeight = FontWeight.w500}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: color, fontSize: fontSize, fontWeight: fontWeight)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ElectrolyticPainter old) =>
      old.t != t || old.code != code || old.valueLabel != valueLabel;
}