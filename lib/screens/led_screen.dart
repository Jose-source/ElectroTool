import 'package:flutter/material.dart';
import 'dart:math';

class LedScreen extends StatefulWidget {
  const LedScreen({super.key});

  @override
  State<LedScreen> createState() => _LedScreenState();
}

class _LedScreenState extends State<LedScreen> {
  final _sourceVoltageController = TextEditingController();
  final _ledVoltageController = TextEditingController();
  final _ledCurrentController = TextEditingController();
  final _ledCountController = TextEditingController(text: '1');

  String _ledConfig = 'Serie';
  double? _resistance;
  double? _power;
  String? _errorMsg;

  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF161B22);

  @override
  void dispose() {
    _sourceVoltageController.dispose();
    _ledVoltageController.dispose();
    _ledCurrentController.dispose();
    _ledCountController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _errorMsg = null;
      _resistance = null;
      _power = null;
    });

    final vs = double.tryParse(_sourceVoltageController.text);
    final vled = double.tryParse(_ledVoltageController.text);
    final iled = double.tryParse(_ledCurrentController.text);
    final count = int.tryParse(_ledCountController.text) ?? 1;

    if (vs == null || vled == null || iled == null) {
      setState(() => _errorMsg = 'Completa todos los campos.');
      return;
    }
    if (vs <= 0 || vled <= 0 || iled <= 0 || count <= 0) {
      setState(() => _errorMsg = 'Los valores deben ser mayores a 0.');
      return;
    }

    final iA = iled / 1000; // mA → A

    if (_ledConfig == 'Serie') {
      final totalVled = vled * count;
      if (vs <= totalVled) {
        setState(() => _errorMsg =
            'El voltaje fuente debe ser mayor al voltaje total de los LEDs (${totalVled.toStringAsFixed(1)} V).');
        return;
      }
      final r = (vs - totalVled) / iA;
      final p = (vs - totalVled) * iA;
      setState(() {
        _resistance = r;
        _power = p;
      });
    } else {
      // Paralelo
      if (vs <= vled) {
        setState(() => _errorMsg =
            'El voltaje fuente debe ser mayor al voltaje del LED (${vled.toStringAsFixed(1)} V).');
        return;
      }
      final r = (vs - vled) / (iA * count);
      final p = (vs - vled) * (iA * count);
      setState(() {
        _resistance = r;
        _power = p;
      });
    }
  }

  String _formatResistance(double r) {
    if (r >= 1000000) return '${(r / 1000000).toStringAsFixed(2)} MΩ';
    if (r >= 1000) return '${(r / 1000).toStringAsFixed(2)} kΩ';
    return '${r.toStringAsFixed(1)} Ω';
  }

  String _formatPower(double p) {
    if (p < 0.001) return '${(p * 1000000).toStringAsFixed(2)} µW';
    if (p < 1) return '${(p * 1000).toStringAsFixed(2)} mW';
    return '${p.toStringAsFixed(3)} W';
  }

  String _recommendedResistor(double r) {
    // E24 series values
    const e24 = [
      1.0, 1.1, 1.2, 1.3, 1.5, 1.6, 1.8, 2.0, 2.2, 2.4, 2.7, 3.0,
      3.3, 3.6, 3.9, 4.3, 4.7, 5.1, 5.6, 6.2, 6.8, 7.5, 8.2, 9.1
    ];
    double best = double.infinity;
    double bestVal = 0;
    for (int exp = 0; exp <= 6; exp++) {
      for (double base in e24) {
        final val = base * pow(10, exp);
        if (val >= r && (val - r).abs() < (best - r).abs()) {
          best = val;
          bestVal = val;
        }
      }
    }
    return _formatResistance(bestVal);
  }

  Widget _buildInput(String label, TextEditingController ctrl, String hint,
      {String? suffix}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          labelStyle: const TextStyle(color: Colors.white54),
          hintStyle: const TextStyle(color: Colors.white24),
          suffixStyle: const TextStyle(color: Colors.cyanAccent),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.cyanAccent),
          ),
        ),
      ),
    );
  }

  Widget _buildLedDiagram() {
    final count = int.tryParse(_ledCountController.text) ?? 1;
    final clamped = count.clamp(1, 5);
    return Container(
      height: 110,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: CustomPaint(
        painter: _LedCircuitPainter(
          ledCount: clamped,
          config: _ledConfig,
          active: _resistance != null,
        ),
      ),
    );
  }

  Widget _buildResultCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.cyanAccent, size: 22),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('LED Calculator'),
        centerTitle: true,
        backgroundColor: _cardColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Diagrama
            _buildLedDiagram(),
            const SizedBox(height: 20),

            // Card de inputs
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Parámetros del circuito',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 14),
                  _buildInput('Voltaje de fuente', _sourceVoltageController,
                      'ej. 12', suffix: 'V'),
                  _buildInput('Voltaje del LED (Vf)',
                      _ledVoltageController, 'ej. 2.0', suffix: 'V'),
                  _buildInput('Corriente del LED', _ledCurrentController,
                      'ej. 20', suffix: 'mA'),
                  _buildInput('Cantidad de LEDs', _ledCountController, 'ej. 3'),

                  // Config serie/paralelo
                  const Text('Configuración',
                      style: TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Serie', 'Paralelo'].map((cfg) {
                      final selected = _ledConfig == cfg;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _ledConfig = cfg),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.cyanAccent.withOpacity(0.15)
                                  : Colors.transparent,
                              border: Border.all(
                                color: selected
                                    ? Colors.cyanAccent
                                    : Colors.white24,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              cfg,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selected
                                    ? Colors.cyanAccent
                                    : Colors.white54,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Botón calcular
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cardColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Calcular',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Error
            if (_errorMsg != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.redAccent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_errorMsg!,
                          style: const TextStyle(
                              color: Colors.redAccent, fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ],

            // Resultados
            if (_resistance != null) ...[
              const SizedBox(height: 20),
              const Text('Resultados',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5)),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildResultCard(
                    'Resistencia',
                    _formatResistance(_resistance!),
                    Icons.cable,
                  ),
                  _buildResultCard(
                    'Potencia',
                    _formatPower(_power!),
                    Icons.flash_on,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Recomendación E24
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.recommend,
                            color: Colors.cyanAccent, size: 16),
                        SizedBox(width: 6),
                        Text('Valor comercial recomendado (E24)',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _recommendedResistor(_resistance!),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Usa una resistencia ≥ ${_formatPower(_power!)} de potencia',
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// ─── Painter del diagrama ────────────────────────────────────────────────────

class _LedCircuitPainter extends CustomPainter {
  final int ledCount;
  final String config;
  final bool active;

  _LedCircuitPainter({
    required this.ledCount,
    required this.config,
    required this.active,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final accent = active ? const Color(0xFF00FFFF) : const Color(0xFF00FFFF).withOpacity(0.35);
    final wirePaint = Paint()
      ..color = accent
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    final ledPaint = Paint()
      ..color = active ? Colors.cyanAccent : Colors.cyanAccent.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    final resPaint = Paint()
      ..color = active ? Colors.orangeAccent : Colors.orangeAccent.withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final cy = size.height / 2;

    if (config == 'Serie') {
      // Dibujar línea base
      final spacing = size.width / (ledCount + 2);
      final y = cy;
      // Wire izquierda (resistencia)
      final rxStart = 12.0;
      final rxEnd = rxStart + spacing * 0.8;
      canvas.drawLine(Offset(rxStart, y), Offset(rxStart + 8, y), wirePaint);
      _drawResistor(canvas, Offset(rxStart + 8, y), Offset(rxEnd, y), resPaint);
      canvas.drawLine(Offset(rxEnd, y), Offset(rxEnd + 4, y), wirePaint);

      double x = rxEnd + 4;
      for (int i = 0; i < ledCount; i++) {
        final ledX = x + spacing * 0.5;
        _drawLed(canvas, Offset(ledX, y), ledPaint, wirePaint);
        canvas.drawLine(Offset(x, y), Offset(ledX - 8, y), wirePaint);
        x = ledX + 8;
        canvas.drawLine(Offset(ledX + 8, y), Offset(x + spacing * 0.3, y),
            wirePaint);
        x += spacing * 0.3;
      }
      // Cerrar circuito
      canvas.drawLine(Offset(x, y), Offset(size.width - 12, y), wirePaint);
      // Batería
      _drawBattery(canvas, Offset(rxStart, y), wirePaint, ledPaint);
      _drawBattery(canvas, Offset(size.width - 12, y), wirePaint, ledPaint,
          right: true);
    } else {
      // Paralelo simplificado
      final y = cy;
      canvas.drawLine(Offset(12, y), Offset(28, y), wirePaint);
      _drawResistor(canvas, Offset(28, y), Offset(60, y), resPaint);
      canvas.drawLine(Offset(60, y), Offset(size.width - 12, y), wirePaint);

      final spacing = (size.width - 100) / (ledCount + 1);
      for (int i = 0; i < ledCount; i++) {
        final lx = 70 + spacing * (i + 1) - spacing / 2;
        final top = y - 22.0;
        final bot = y + 22.0;
        canvas.drawLine(Offset(lx, y - 5), Offset(lx, top), wirePaint);
        canvas.drawLine(Offset(lx, y + 5), Offset(lx, bot), wirePaint);
        _drawLed(canvas, Offset(lx, y), ledPaint, wirePaint, vertical: true);
      }
      _drawBattery(canvas, Offset(12, y), wirePaint, ledPaint);
      _drawBattery(canvas, Offset(size.width - 12, y), wirePaint, ledPaint,
          right: true);
    }
  }

  void _drawLed(Canvas canvas, Offset center, Paint fill, Paint wire,
      {bool vertical = false}) {
    final path = Path();
    const s = 7.0;
    if (!vertical) {
      path.moveTo(center.dx - s, center.dy - s);
      path.lineTo(center.dx - s, center.dy + s);
      path.lineTo(center.dx + s, center.dy);
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawLine(
          Offset(center.dx + s, center.dy - s),
          Offset(center.dx + s, center.dy + s),
          wire..strokeWidth = 2);
    } else {
      path.moveTo(center.dx - s, center.dy - s);
      path.lineTo(center.dx + s, center.dy - s);
      path.lineTo(center.dx, center.dy + s);
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawLine(
          Offset(center.dx - s, center.dy + s),
          Offset(center.dx + s, center.dy + s),
          wire..strokeWidth = 2);
    }
  }

  void _drawResistor(Canvas canvas, Offset start, Offset end, Paint paint) {
    const h = 6.0;
    final steps = 5;
    final dx = (end.dx - start.dx) / steps;
    final path = Path()..moveTo(start.dx, start.dy);
    for (int i = 0; i < steps; i++) {
      final x1 = start.dx + dx * i;
      final x2 = start.dx + dx * (i + 0.5);
      final x3 = start.dx + dx * (i + 1);
      path.lineTo(x1, start.dy);
      path.lineTo(x2, start.dy + (i.isEven ? -h : h));
      path.lineTo(x3, start.dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawBattery(Canvas canvas, Offset pos, Paint wire, Paint fill,
      {bool right = false}) {
    final bPaint = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final x = right ? pos.dx - 2 : pos.dx + 2;
    canvas.drawLine(Offset(x, pos.dy - 8), Offset(x, pos.dy + 8), bPaint);
    final x2 = right ? pos.dx - 5 : pos.dx + 5;
    canvas.drawLine(Offset(x2, pos.dy - 5), Offset(x2, pos.dy + 5), bPaint);
  }

  @override
  bool shouldRepaint(_LedCircuitPainter old) =>
      old.ledCount != ledCount ||
      old.config != config ||
      old.active != active;
}