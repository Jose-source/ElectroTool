// lib/screens/divider_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/divider_calculator.dart';

// ─── COLORES GLOBALES ─────────────────────────────────────────────────────────
const _bg = Color(0xFF0D1117);
const _card = Color(0xFF161B22);
const _accent = Colors.cyanAccent;
const _border = Colors.white24;
const _textPrimary = Colors.white;
const _textSec = Colors.white54;

class DividerScreen extends StatefulWidget {
  const DividerScreen({super.key});

  @override
  State<DividerScreen> createState() => _DividerScreenState();
}

class _DividerScreenState extends State<DividerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  // ── Modo tensión ──────────────────────────────────────────────────────────────
  // 0 = calcular Vout | 1 = calcular R2 | 2 = calcular R1
  int _voltageMode = 0;
  bool _withLoad = false;

  final _vinC = TextEditingController();
  final _r1vC = TextEditingController();
  final _r2vC = TextEditingController();
  final _voutC = TextEditingController();
  final _rlC = TextEditingController();

  VoltageDividerResult? _vResult;
  double? _vCalcR; // R calculada en modos 1/2
  String _vError = "";

  // ── Modo corriente ────────────────────────────────────────────────────────────
  // 0 = calcular I1/I2 | 1 = calcular R1 | 2 = calcular R2
  int _currentMode = 0;

  final _itC = TextEditingController();
  final _r1cC = TextEditingController();
  final _r2cC = TextEditingController();
  final _i1C = TextEditingController();
  final _i2C = TextEditingController();

  CurrentDividerResult? _cResult;
  double? _cCalcR;
  String _cError = "";

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    for (final c in [_vinC, _r1vC, _r2vC, _voutC, _rlC, _itC, _r1cC, _r2cC, _i1C, _i2C]) {
      c.dispose();
    }
    super.dispose();
  }

  // ─── CALCULAR TENSIÓN ─────────────────────────────────────────────────────────
  void _calcVoltage() {
    setState(() {
      _vError = "";
      _vResult = null;
      _vCalcR = null;
    });

    try {
      switch (_voltageMode) {
        case 0: // calcular Vout
          final vin = DividerCalculator.parseValue(_vinC.text);
          final r1 = DividerCalculator.parseValue(_r1vC.text);
          final r2 = DividerCalculator.parseValue(_r2vC.text);
          final rl = _withLoad ? DividerCalculator.parseValue(_rlC.text) : null;
          if (vin == null || r1 == null || r2 == null) throw "Rellena Vin, R1 y R2";
          if (_withLoad && rl == null) throw "Rellena el valor de RL";
          if (r1 <= 0 || r2 <= 0) throw "Las resistencias deben ser > 0";
          setState(() {
            _vResult = DividerCalculator.calcVout(vin: vin, r1: r1, r2: r2, rl: rl);
          });

        case 1: // calcular R2
          final vin = DividerCalculator.parseValue(_vinC.text);
          final vout = DividerCalculator.parseValue(_voutC.text);
          final r1 = DividerCalculator.parseValue(_r1vC.text);
          if (vin == null || vout == null || r1 == null) throw "Rellena Vin, Vout y R1";
          if (vout >= vin) throw "Vout debe ser menor que Vin";
          if (r1 <= 0) throw "R1 debe ser > 0";
          final r2 = DividerCalculator.calcR2fromVout(vin: vin, vout: vout, r1: r1);
          setState(() {
            _vCalcR = r2;
            _vResult = DividerCalculator.calcVout(vin: vin, r1: r1, r2: r2);
          });

        case 2: // calcular R1
          final vin = DividerCalculator.parseValue(_vinC.text);
          final vout = DividerCalculator.parseValue(_voutC.text);
          final r2 = DividerCalculator.parseValue(_r2vC.text);
          if (vin == null || vout == null || r2 == null) throw "Rellena Vin, Vout y R2";
          if (vout >= vin) throw "Vout debe ser menor que Vin";
          if (r2 <= 0) throw "R2 debe ser > 0";
          final r1 = DividerCalculator.calcR1fromVout(vin: vin, vout: vout, r2: r2);
          setState(() {
            _vCalcR = r1;
            _vResult = DividerCalculator.calcVout(vin: vin, r1: r1, r2: r2);
          });
      }
    } catch (e) {
      setState(() => _vError = e.toString());
    }
  }

  // ─── CALCULAR CORRIENTE ───────────────────────────────────────────────────────
  void _calcCurrent() {
    setState(() {
      _cError = "";
      _cResult = null;
      _cCalcR = null;
    });

    try {
      switch (_currentMode) {
        case 0: // calcular I1/I2
          final it = DividerCalculator.parseValue(_itC.text, isCurrent: true);
          final r1 = DividerCalculator.parseValue(_r1cC.text);
          final r2 = DividerCalculator.parseValue(_r2cC.text);
          if (it == null || r1 == null || r2 == null) throw "Rellena Itotal, R1 y R2";
          if (r1 <= 0 || r2 <= 0) throw "Las resistencias deben ser > 0";
          setState(() {
            _cResult = DividerCalculator.calcCurrentSplit(itotal: it, r1: r1, r2: r2);
          });

        case 1: // calcular R1
          final it = DividerCalculator.parseValue(_itC.text, isCurrent: true);
          final i1 = DividerCalculator.parseValue(_i1C.text, isCurrent: true);
          final r2 = DividerCalculator.parseValue(_r2cC.text);
          if (it == null || i1 == null || r2 == null) throw "Rellena Itotal, I1 y R2";
          if (i1 >= it) throw "I1 debe ser menor que Itotal";
          if (r2 <= 0) throw "R2 debe ser > 0";
          final r1 = DividerCalculator.calcR1forCurrent(itotal: it, i1: i1, r2: r2);
          setState(() {
            _cCalcR = r1;
            _cResult = DividerCalculator.calcCurrentSplit(itotal: it, r1: r1, r2: r2);
          });

        case 2: // calcular R2
          final it = DividerCalculator.parseValue(_itC.text, isCurrent: true);
          final i2 = DividerCalculator.parseValue(_i2C.text, isCurrent: true);
          final r1 = DividerCalculator.parseValue(_r1cC.text);
          if (it == null || i2 == null || r1 == null) throw "Rellena Itotal, I2 y R1";
          if (i2 >= it) throw "I2 debe ser menor que Itotal";
          if (r1 <= 0) throw "R1 debe ser > 0";
          final r2 = DividerCalculator.calcR2forCurrent(itotal: it, i2: i2, r1: r1);
          setState(() {
            _cCalcR = r2;
            _cResult = DividerCalculator.calcCurrentSplit(itotal: it, r1: r1, r2: r2);
          });
      }
    } catch (e) {
      setState(() => _cError = e.toString());
    }
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        centerTitle: true,
        title: const Text(
          "Divisor de Tensión / Corriente",
          style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 16),
        ),
        iconTheme: const IconThemeData(color: _textPrimary),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: _accent,
          labelColor: _accent,
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(text: "⚡  TENSIÓN"),
            Tab(text: "〜  CORRIENTE"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildVoltageTab(),
          _buildCurrentTab(),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════════
  // TAB TENSIÓN
  // ═══════════════════════════════════════════════════════════════════════════════
  Widget _buildVoltageTab() {
    final r = _vResult;
    final vin = DividerCalculator.parseValue(_vinC.text) ?? 0;

    // Potencia total para intensidad del glow en el diagrama
    final totalP = r != null ? r.pr1 + r.pr2 : 0.0;
    final p1Frac = totalP > 0 ? (r!.pr1 / totalP).clamp(0.0, 1.0) : 0.5;
    final p2Frac = totalP > 0 ? (r!.pr2 / totalP).clamp(0.0, 1.0) : 0.5;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Diagrama ────────────────────────────────────────────────────────
          Center(
            child: SizedBox(
              height: 200,
              width: 260,
              child: CustomPaint(
                painter: _VoltageDividerPainter(
                  p1Heat: p1Frac,
                  p2Heat: p2Frac,
                  withLoad: _withLoad,
                  vout: r?.vout ?? 0,
                  vin: vin,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ── Selector de modo ─────────────────────────────────────────────────
          _sectionLabel("CALCULAR"),
          _segmented(
            options: const ["Vout", "R2", "R1"],
            selected: _voltageMode,
            onTap: (i) => setState(() {
              _voltageMode = i;
              _vResult = null;
              _vCalcR = null;
              _vError = "";
            }),
          ),

          const SizedBox(height: 14),

          // ── Campos según modo ────────────────────────────────────────────────
          _field(controller: _vinC, label: "Vin", suffix: "V",
              hint: "Ej: 12, 5, 3.3"),
          if (_voltageMode != 0)
            _field(controller: _voutC, label: "Vout deseado", suffix: "V",
                hint: "Ej: 3.3, 2.5"),
          if (_voltageMode != 2)
            _field(controller: _r1vC, label: "R1", suffix: "Ω",
                hint: "Ej: 10k, 4.7k"),
          if (_voltageMode != 1)
            _field(controller: _r2vC, label: "R2", suffix: "Ω",
                hint: "Ej: 4.7k, 2.2k"),

          // ── Con carga ────────────────────────────────────────────────────────
          if (_voltageMode == 0) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Checkbox(
                  value: _withLoad,
                  activeColor: _accent,
                  checkColor: Colors.black,
                  side: const BorderSide(color: _border),
                  onChanged: (v) => setState(() {
                    _withLoad = v!;
                    _vResult = null;
                    _vError = "";
                  }),
                ),
                const Text("Incluir resistencia de carga (RL)",
                    style: TextStyle(color: _textSec, fontSize: 13)),
              ],
            ),
            if (_withLoad)
              _field(controller: _rlC, label: "RL (carga)", suffix: "Ω",
                  hint: "Ej: 10k, 100k"),
          ],

          const SizedBox(height: 14),

          // ── Botón calcular ───────────────────────────────────────────────────
          _calcButton("Calcular", _calcVoltage),

          const SizedBox(height: 16),

          // ── Error ────────────────────────────────────────────────────────────
          if (_vError.isNotEmpty) _errorCard(_vError),

          // ── Resultado calculado (R) ──────────────────────────────────────────
          if (_vCalcR != null && _vCalcR!.isFinite) ...[
            _mainResultCard(
              label: _voltageMode == 1 ? "R2 necesaria" : "R1 necesaria",
              value: DividerCalculator.formatR(_vCalcR!),
            ),
            const SizedBox(height: 8),
            _e24Card(_vCalcR!),
            const SizedBox(height: 12),
          ],

          // ── Resultados derivados ──────────────────────────────────────────────
          if (r != null) ...[
            if (_voltageMode == 0)
              _mainResultCard(label: "Vout", value: DividerCalculator.formatV(r.vout)),
            const SizedBox(height: 10),
            _detailsGrid([
              if (_voltageMode == 0 && _withLoad)
                _DetailItem("Vout sin carga", DividerCalculator.formatV(r.voutIdeal)),
              if (_withLoad)
                _DetailItem("Error por carga", "${r.loadError.toStringAsFixed(2)}%"),
              _DetailItem("Corriente", DividerCalculator.formatI(r.current)),
              _DetailItem("P en R1", DividerCalculator.formatP(r.pr1)),
              _DetailItem("P en R2", DividerCalculator.formatP(r.pr2)),
              _DetailItem("P total", DividerCalculator.formatP(r.pr1 + r.pr2)),
            ]),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════════
  // TAB CORRIENTE
  // ═══════════════════════════════════════════════════════════════════════════════
  Widget _buildCurrentTab() {
    final r = _cResult;
    final it = DividerCalculator.parseValue(_itC.text, isCurrent: true) ?? 0;

    final i1Frac = r != null && it > 0 ? (r.i1 / it).clamp(0.0, 1.0) : 0.5;
    final i2Frac = r != null && it > 0 ? (r.i2 / it).clamp(0.0, 1.0) : 0.5;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Diagrama ────────────────────────────────────────────────────────
          Center(
            child: SizedBox(
              height: 200,
              width: 280,
              child: CustomPaint(
                painter: _CurrentDividerPainter(
                  i1Frac: i1Frac,
                  i2Frac: i2Frac,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ── Selector de modo ─────────────────────────────────────────────────
          _sectionLabel("CALCULAR"),
          _segmented(
            options: const ["I1 / I2", "R1", "R2"],
            selected: _currentMode,
            onTap: (i) => setState(() {
              _currentMode = i;
              _cResult = null;
              _cCalcR = null;
              _cError = "";
            }),
          ),

          const SizedBox(height: 14),

          // ── Campos ───────────────────────────────────────────────────────────
          _field(controller: _itC, label: "Itotal", suffix: "A",
              hint: "Ej: 100m, 50mA, 0.1"),
          if (_currentMode == 1)
            _field(controller: _i1C, label: "I1 deseada", suffix: "A",
                hint: "Ej: 60m, 0.06"),
          if (_currentMode == 2)
            _field(controller: _i2C, label: "I2 deseada", suffix: "A",
                hint: "Ej: 40m, 0.04"),
          if (_currentMode != 1)
            _field(controller: _r1cC, label: "R1", suffix: "Ω",
                hint: "Ej: 100, 470"),
          if (_currentMode != 2)
            _field(controller: _r2cC, label: "R2", suffix: "Ω",
                hint: "Ej: 150, 680"),

          const SizedBox(height: 14),

          _calcButton("Calcular", _calcCurrent),

          const SizedBox(height: 16),

          if (_cError.isNotEmpty) _errorCard(_cError),

          // ── Resultado R calculada ─────────────────────────────────────────────
          if (_cCalcR != null && _cCalcR!.isFinite) ...[
            _mainResultCard(
              label: _currentMode == 1 ? "R1 necesaria" : "R2 necesaria",
              value: DividerCalculator.formatR(_cCalcR!),
            ),
            const SizedBox(height: 8),
            _e24Card(_cCalcR!),
            const SizedBox(height: 12),
          ],

          // ── Resultados derivados ──────────────────────────────────────────────
          if (r != null) ...[
            Row(
              children: [
                Expanded(
                  child: _mainResultCard(
                      label: "I₁", value: DividerCalculator.formatI(r.i1)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _mainResultCard(
                      label: "I₂", value: DividerCalculator.formatI(r.i2)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _detailsGrid([
              _DetailItem("Tensión en ramas", DividerCalculator.formatV(r.voltage)),
              _DetailItem("P en R1", DividerCalculator.formatP(r.pr1)),
              _DetailItem("P en R2", DividerCalculator.formatP(r.pr2)),
              _DetailItem("P total", DividerCalculator.formatP(r.pr1 + r.pr2)),
            ]),
          ],
        ],
      ),
    );
  }

  // ─── WIDGETS COMPARTIDOS ──────────────────────────────────────────────────────

  Widget _sectionLabel(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(
                color: _textSec,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600)),
      );

  Widget _segmented({
    required List<String> options,
    required int selected,
    required void Function(int) onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final active = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? _accent.withOpacity(0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: active
                      ? Border.all(color: _accent.withOpacity(0.5))
                      : Border.all(color: Colors.transparent),
                ),
                child: Text(
                  options[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: active ? _accent : _textSec,
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String suffix,
    String hint = "",
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(label),
          Container(
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border),
            ),
            child: TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: _textPrimary, fontSize: 15),
              cursorColor: _accent,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                border: InputBorder.none,
                suffixText: suffix,
                suffixStyle:
                    const TextStyle(color: _accent, fontSize: 15),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    RegExp(r'[\d.,kKmMgGuUµnNoOrR]')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _calcButton(String label, VoidCallback onTap) => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: _card,
            foregroundColor: _accent,
            side: const BorderSide(color: _accent, width: 1),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      );

  Widget _mainResultCard({required String label, required String value}) =>
      Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: _accent.withOpacity(0.30)),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    color: _textSec, fontSize: 12, letterSpacing: 1.2)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    color: _accent,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5)),
          ],
        ),
      );

  Widget _e24Card(double ohms) {
    final e = DividerCalculator.nearestE24(ohms);
    if (e.value <= 0) return const SizedBox();
    final sign = e.error >= 0 ? "+" : "";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_fix_high_rounded,
              color: Colors.amber, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "E24 más cercana: ${DividerCalculator.formatR(e.value)}  "
              "(error $sign${e.error.toStringAsFixed(2)}%)",
              style: const TextStyle(color: Colors.amber, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String text) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.09),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.redAccent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.redAccent, fontSize: 13)),
            ),
          ],
        ),
      );

  Widget _detailsGrid(List<_DetailItem> items) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((item) {
        return Container(
          width: (MediaQuery.of(context).size.width - 52) / 2,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.label,
                  style: const TextStyle(
                      color: _textSec, fontSize: 11, letterSpacing: 1.1)),
              const SizedBox(height: 4),
              Text(item.value,
                  style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _DetailItem {
  final String label;
  final String value;
  const _DetailItem(this.label, this.value);
}

// ═══════════════════════════════════════════════════════════════════════════════
// DIAGRAMA DIVISOR DE TENSIÓN
// ═══════════════════════════════════════════════════════════════════════════════
class _VoltageDividerPainter extends CustomPainter {
  final double p1Heat; // 0..1
  final double p2Heat;
  final bool withLoad;
  final double vout;
  final double vin;

  const _VoltageDividerPainter({
    required this.p1Heat,
    required this.p2Heat,
    required this.withLoad,
    required this.vout,
    required this.vin,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Coordenadas clave
    final double leftX = w * 0.18;
    final double rightX = w * 0.62;
    final double topY = h * 0.08;
    final double midY = h * 0.52;
    final double botY = h * 0.94;
    final double rlX = w * 0.88;

    final wirePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final accentPaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.7)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // ── Rama izquierda (fuente) ──────────────────────────────────────────────
    // Línea vertical izquierda
    canvas.drawLine(Offset(leftX, topY), Offset(leftX, botY), wirePaint);

    // Símbolo de fuente (círculo con +/-)
    _drawSource(canvas, Offset(leftX, h * 0.5), 18, vin);

    // Líneas horizontales superior e inferior
    canvas.drawLine(Offset(leftX, topY), Offset(rightX, topY), wirePaint);
    canvas.drawLine(Offset(leftX, botY), Offset(rightX, botY), wirePaint);

    // ── R1 (arriba) ──────────────────────────────────────────────────────────
    _drawResistor(canvas, Offset(rightX, topY), Offset(rightX, midY),
        heat: p1Heat, label: "R1");

    // ── R2 (abajo) ──────────────────────────────────────────────────────────
    _drawResistor(canvas, Offset(rightX, midY), Offset(rightX, botY),
        heat: p2Heat, label: "R2");

    // ── Nodo central (Vout) ───────────────────────────────────────────────────
    final nodePaint = Paint()..color = Colors.cyanAccent;
    canvas.drawCircle(Offset(rightX, midY), 4, nodePaint);

    // Línea horizontal hacia Vout label
    canvas.drawLine(Offset(rightX, midY), Offset(rightX + 28, midY), accentPaint);

    // Label Vout
    _drawText(canvas, "Vout", Offset(rightX + 32, midY - 8),
        color: Colors.cyanAccent, fontSize: 11);

    // ── RL opcional ───────────────────────────────────────────────────────────
    if (withLoad) {
      canvas.drawLine(Offset(rightX + 28, midY), Offset(rlX, midY), accentPaint);
      canvas.drawLine(Offset(rlX, midY), Offset(rlX, botY), accentPaint);
      canvas.drawLine(Offset(rlX, botY), Offset(rightX, botY), accentPaint);
      _drawResistorH(canvas, Offset(rlX, midY + 10), Offset(rlX, midY + 55),
          label: "RL", color: Colors.cyanAccent.withOpacity(0.8));
    }

    // ── GND símbolo ───────────────────────────────────────────────────────────
    _drawGnd(canvas, Offset(rightX, botY));
  }

  void _drawResistor(Canvas canvas, Offset top, Offset bot,
      {double heat = 0.5, String label = ""}) {
    final double cx = top.dx;
    final double ty = top.dy;
    final double by = bot.dy;
    final double cy = (ty + by) / 2;
    final double rH = (by - ty) * 0.38;
    const double rW = 14.0;

    // Alambres
    final wire = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(cx, ty), Offset(cx, cy - rH), wire);
    canvas.drawLine(Offset(cx, cy + rH), Offset(cx, by), wire);

    // Cuerpo con calor
    final heatColor = Color.lerp(
      const Color(0xFF1E88E5),
      const Color(0xFFFF5252),
      heat,
    )!;

    final bodyRect =
        Rect.fromCenter(center: Offset(cx, cy), width: rW * 2, height: rH * 2);
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [heatColor.withOpacity(0.9), heatColor.withOpacity(0.5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bodyRect);

    canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)), bodyPaint);

    final borderPaint = Paint()
      ..color = heatColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)), borderPaint);

    if (label.isNotEmpty) {
      _drawText(canvas, label, Offset(cx + rW + 5, cy - 7),
          color: Colors.white54, fontSize: 10.5);
    }
  }

  void _drawResistorH(Canvas canvas, Offset top, Offset bot,
      {String label = "", Color? color}) {
    // Versión vertical reutilizada para RL
    _drawResistor(canvas, top, bot, heat: 0.3, label: label);
  }

  void _drawSource(Canvas canvas, Offset center, double r, double vin) {
    final circlePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, r, circlePaint);

    _drawText(canvas, "+", Offset(center.dx - 5, center.dy - 16),
        color: Colors.white54, fontSize: 12);
    _drawText(canvas, "−", Offset(center.dx - 5, center.dy + 2),
        color: Colors.white54, fontSize: 14);

    if (vin > 0) {
      _drawText(canvas, DividerCalculator.formatV(vin),
          Offset(center.dx - 22, center.dy + 22),
          color: Colors.cyanAccent, fontSize: 10);
    }
  }

  void _drawGnd(Canvas canvas, Offset pos) {
    final p = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pos, Offset(pos.dx, pos.dy + 6), p);
    canvas.drawLine(Offset(pos.dx - 10, pos.dy + 6),
        Offset(pos.dx + 10, pos.dy + 6), p);
    canvas.drawLine(Offset(pos.dx - 6, pos.dy + 10),
        Offset(pos.dx + 6, pos.dy + 10), p);
    canvas.drawLine(Offset(pos.dx - 2, pos.dy + 14),
        Offset(pos.dx + 2, pos.dy + 14), p);
  }

  void _drawText(Canvas canvas, String text, Offset pos,
      {Color color = Colors.white54, double fontSize = 11}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: color, fontSize: fontSize, fontWeight: FontWeight.w500)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _VoltageDividerPainter old) =>
      old.p1Heat != p1Heat ||
      old.p2Heat != p2Heat ||
      old.withLoad != withLoad ||
      old.vin != vin;
}

// ═══════════════════════════════════════════════════════════════════════════════
// DIAGRAMA DIVISOR DE CORRIENTE
// ═══════════════════════════════════════════════════════════════════════════════
class _CurrentDividerPainter extends CustomPainter {
  final double i1Frac; // proporción de I que va por R1
  final double i2Frac;

  const _CurrentDividerPainter({
    required this.i1Frac,
    required this.i2Frac,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final double srcX = w * 0.12;
    final double n1X = w * 0.35; // nodo izquierdo
    final double n2X = w * 0.75; // nodo derecho
    final double r1Y = h * 0.30;
    final double r2Y = h * 0.68;
    final double topY = h * 0.10;
    final double botY = h * 0.92;
    final double midY = (topY + botY) / 2;

    final wire = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // ── Fuente de corriente ──────────────────────────────────────────────────
    _drawCurrentSource(canvas, Offset(srcX, midY), 20);

    // Línea superior fuente → n1
    canvas.drawLine(Offset(srcX, topY), Offset(n1X, topY), wire);
    // Línea inferior fuente → n1
    canvas.drawLine(Offset(srcX, botY), Offset(n1X, botY), wire);

    // Línea superior n1 → n2
    canvas.drawLine(Offset(n1X, topY), Offset(n2X, topY), wire);
    // Línea inferior n1 → n2
    canvas.drawLine(Offset(n1X, botY), Offset(n2X, botY), wire);

    // Línea vertical n2 superior → inferior
    canvas.drawLine(Offset(n2X, topY), Offset(n2X, botY), wire);

    // ── R1 (rama superior) ───────────────────────────────────────────────────
    _drawResistorH(canvas,
        left: Offset(n1X, r1Y - 12),
        right: Offset(n2X, r1Y - 12),
        heat: i1Frac,
        label: "R1",
        iLabel: "I₁");

    // ── R2 (rama inferior) ───────────────────────────────────────────────────
    _drawResistorH(canvas,
        left: Offset(n1X, r2Y + 12),
        right: Offset(n2X, r2Y + 12),
        heat: i2Frac,
        label: "R2",
        iLabel: "I₂");

    // ── Nodos ────────────────────────────────────────────────────────────────
    final nodePaint = Paint()..color = Colors.cyanAccent;
    canvas.drawCircle(Offset(n1X, topY), 3.5, nodePaint);
    canvas.drawCircle(Offset(n1X, botY), 3.5, nodePaint);
    canvas.drawCircle(Offset(n2X, topY), 3.5, nodePaint);
    canvas.drawCircle(Offset(n2X, botY), 3.5, nodePaint);

    // Líneas de rama R1 y R2
    canvas.drawLine(Offset(n1X, topY), Offset(n1X, r1Y - 12), wire);
    canvas.drawLine(Offset(n2X, topY), Offset(n2X, r1Y - 12), wire);
    canvas.drawLine(Offset(n1X, botY), Offset(n1X, r2Y + 12), wire);
    canvas.drawLine(Offset(n2X, botY), Offset(n2X, r2Y + 12), wire);
  }

  void _drawResistorH(Canvas canvas,
      {required Offset left,
      required Offset right,
      double heat = 0.5,
      String label = "",
      String iLabel = ""}) {
    final double cy = left.dy;
    final double lx = left.dx;
    final double rx = right.dx;
    final double cx = (lx + rx) / 2;
    const double rW = 28.0;
    const double rH = 11.0;

    final wire = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(lx, cy), Offset(cx - rW, cy), wire);
    canvas.drawLine(Offset(cx + rW, cy), Offset(rx, cy), wire);

    final heatColor = Color.lerp(
      const Color(0xFF1E88E5),
      const Color(0xFFFF5252),
      heat,
    )!;

    final bodyRect =
        Rect.fromCenter(center: Offset(cx, cy), width: rW * 2, height: rH * 2);
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [heatColor.withOpacity(0.9), heatColor.withOpacity(0.5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bodyRect);

    canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)), bodyPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)),
        Paint()
          ..color = heatColor
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke);

    if (label.isNotEmpty) {
      _drawText(canvas, label, Offset(cx - 8, cy - rH - 13),
          color: Colors.white54, fontSize: 10.5);
    }

    // Flecha de corriente proporcional
    if (heat > 0.05) {
      final arrowColor = Color.lerp(
          Colors.cyanAccent.withOpacity(0.4),
          Colors.cyanAccent,
          heat)!;
      _drawArrow(canvas, Offset(cx - 16, cy + rH + 5),
          Offset(cx + 16, cy + rH + 5), arrowColor);
      if (iLabel.isNotEmpty) {
        _drawText(canvas, iLabel, Offset(cx + 18, cy + rH + 1),
            color: arrowColor, fontSize: 10);
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset from, Offset to, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(from, to, p);
    // Cabeza de flecha
    final arrowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - 6, to.dy - 4)
      ..lineTo(to.dx - 6, to.dy + 4)
      ..close();
    canvas.drawPath(path, arrowPaint);
  }

  void _drawCurrentSource(Canvas canvas, Offset center, double r) {
    final p = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, r, p);

    // Flecha dentro del círculo
    _drawArrow(
      canvas,
      Offset(center.dx, center.dy + r * 0.6),
      Offset(center.dx, center.dy - r * 0.6),
      Colors.cyanAccent.withOpacity(0.8),
    );

    // Líneas verticales de conexión
    final wire = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.8;
    canvas.drawLine(
        Offset(center.dx, center.dy - r), Offset(center.dx, center.dy - r * 2.5), wire);
    canvas.drawLine(
        Offset(center.dx, center.dy + r), Offset(center.dx, center.dy + r * 2.5), wire);
  }

  void _drawText(Canvas canvas, String text, Offset pos,
      {Color color = Colors.white54, double fontSize = 11}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              color: color, fontSize: fontSize, fontWeight: FontWeight.w500)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _CurrentDividerPainter old) =>
      old.i1Frac != i1Frac || old.i2Frac != i2Frac;
}