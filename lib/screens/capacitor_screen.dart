// lib/screens/capacitor_screen.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/capacitor_calculator.dart';
import '../widgets/capacitor_view.dart';

const _bg    = Color(0xFF0D1117);
const _card  = Color(0xFF161B22);
const _accent = Colors.cyanAccent;
const _border = Colors.white24;
const _textPrimary = Colors.white;
const _textSec     = Colors.white54;

class CapacitorScreen extends StatefulWidget {
  const CapacitorScreen({super.key});

  @override
  State<CapacitorScreen> createState() => _CapacitorScreenState();
}

class _CapacitorScreenState extends State<CapacitorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  // ── Tab 1: Código ─────────────────────────────────────────────────────────
  bool _codeReverse = false;
  CapacitorType _capType = CapacitorType.ceramic;
  final _codeCtrl    = TextEditingController();
  final _reverseCtrl = TextEditingController();
  String _selectedTol = "K";
  CapacitorCodeResult? _codeResult;
  String? _reverseCode;
  String _codeError = "";

  // ── Tab 2: Conversión ─────────────────────────────────────────────────────
  final _convCtrl = TextEditingController();
  String _convUnit = "nF";
  CapacitorConversionResult? _convResult;

  // ── Tab 3: RC ─────────────────────────────────────────────────────────────
  int _rcMode = 0; // 0=tau, 1=V(t), 2=t(V)
  final _rcRCtrl  = TextEditingController();
  final _rcCCtrl  = TextEditingController();
  final _rcVinCtrl = TextEditingController();
  final _rcTCtrl   = TextEditingController();
  final _rcVxCtrl  = TextEditingController();
  RCResult? _rcResult;
  String _rcError = "";

  // Punto marcado en la curva (0..1 en x, 0..1 en y)
  double? _curveMarkerX;
  double? _curveMarkerY;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    for (final c in [
      _codeCtrl, _reverseCtrl, _convCtrl,
      _rcRCtrl, _rcCCtrl, _rcVinCtrl, _rcTCtrl, _rcVxCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ─── Lógica Tab 1 ─────────────────────────────────────────────────────────
  void _calcCode() {
    setState(() {
      _codeError = "";
      _codeResult = null;
    });
    if (_codeReverse) {
      final pF = CapacitorCalculator.parseCapacitance(_reverseCtrl.text);
      if (pF == null || pF <= 0) {
        setState(() => _codeError = "Valor no reconocido. Ej: 100nF, 4.7µF, 220pF");
        return;
      }
      final code = CapacitorCalculator.encodeCode(pF);
      setState(() {
        _reverseCode = code ?? "Sin código estándar";
        _codeResult  = CapacitorCodeResult(picofarads: pF);
      });
    } else {
      final input = _codeCtrl.text.trim();
      if (input.isEmpty) {
        setState(() => _codeError = "Ingresa un código de 2 o 3 dígitos");
        return;
      }
      final result = CapacitorCalculator.decodeCode(input);
      if (result == null) {
        setState(() => _codeError = "Código inválido. Usa 2 o 3 dígitos numéricos");
        return;
      }
      setState(() => _codeResult = result);
    }
  }

  String get _viewCode {
    if (_codeReverse) return _reverseCode ?? "---";
    return _codeCtrl.text.trim().isEmpty ? "---" : _codeCtrl.text.trim();
  }

  String get _viewLabel =>
      _codeResult != null
          ? CapacitorCalculator.formatCapacitance(_codeResult!.picofarads)
          : "";

  // ─── Lógica Tab 2 ─────────────────────────────────────────────────────────
  void _calcConv() {
    final val = double.tryParse(_convCtrl.text.replaceAll(',', '.'));
    if (val == null) { setState(() => _convResult = null); return; }
    setState(() => _convResult = CapacitorCalculator.convert(val, _convUnit));
  }

  // ─── Lógica Tab 3 ─────────────────────────────────────────────────────────
  void _calcRC() {
    setState(() { _rcError = ""; _rcResult = null; _curveMarkerX = null; _curveMarkerY = null; });
    try {
      final r = CapacitorCalculator.parseResistance(_rcRCtrl.text);
      final cPF = CapacitorCalculator.parseCapacitance(_rcCCtrl.text);
      if (r == null || r <= 0) throw "Ingresa una resistencia válida (ej: 10k, 4.7k)";
      if (cPF == null || cPF <= 0) throw "Ingresa una capacitancia válida (ej: 100nF, 10µF)";
      final cF = cPF * 1e-12;

      double? vin, tt, vx;

      if (_rcMode == 1) {
        vin = double.tryParse(_rcVinCtrl.text.replaceAll(',', '.'));
        tt  = CapacitorCalculator.parseTime(_rcTCtrl.text);
        if (vin == null || vin <= 0) throw "Ingresa Vin válido";
        if (tt == null || tt <= 0)   throw "Ingresa tiempo válido (ej: 5ms, 100µs)";
      }
      if (_rcMode == 2) {
        vin = double.tryParse(_rcVinCtrl.text.replaceAll(',', '.'));
        vx  = double.tryParse(_rcVxCtrl.text.replaceAll(',', '.'));
        if (vin == null || vin <= 0) throw "Ingresa Vin válido";
        if (vx == null || vx <= 0 || vx >= vin) throw "Vx debe ser menor que Vin";
      }

      final res = CapacitorCalculator.calcRC(
        ohms: r,
        farads: cF,
        vin: vin,
        targetTime: tt,
        targetVoltage: vx,
      );

      // Marcador en curva
      if (_rcMode == 1 && tt != null && vin != null) {
        final tau = res.tau;
        _curveMarkerX = (tt / (5 * tau)).clamp(0.0, 1.0);
        _curveMarkerY = (1 - exp(-tt / tau)).clamp(0.0, 1.0);
      } else if (_rcMode == 2 && vx != null && vin != null && res.timeForV != null) {
        final tau = res.tau;
        _curveMarkerX = (res.timeForV! / (5 * tau)).clamp(0.0, 1.0);
        _curveMarkerY = (vx / vin).clamp(0.0, 1.0);
      }

      setState(() => _rcResult = res);
    } catch (e) {
      setState(() => _rcError = e.toString());
    }
  }

  // ─── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        centerTitle: true,
        title: const Text("Condensadores",
            style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
        iconTheme: const IconThemeData(color: _textPrimary),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: _accent,
          labelColor: _accent,
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(text: "CÓDIGO"),
            Tab(text: "CONVERSIÓN"),
            Tab(text: "RC"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildCodeTab(),
          _buildConvTab(),
          _buildRCTab(),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TAB 1 — CÓDIGO
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildCodeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tipo de capacitor
          _sectionLabel("TIPO"),
          _segmented(
            options: const ["Cerámico", "Electrolítico"],
            selected: _capType == CapacitorType.ceramic ? 0 : 1,
            onTap: (i) => setState(() =>
                _capType = i == 0 ? CapacitorType.ceramic : CapacitorType.electrolytic),
          ),

          const SizedBox(height: 14),

          // Vista animada
          Center(
            child: CapacitorView(
              code: _viewCode,
              type: _capType,
              valueLabel: _viewLabel,
            ),
          ),

          const SizedBox(height: 12),

          // Modo directo / inverso
          _sectionLabel("MODO"),
          _segmented(
            options: const ["Código → Valor", "Valor → Código"],
            selected: _codeReverse ? 1 : 0,
            onTap: (i) => setState(() {
              _codeReverse = i == 1;
              _codeResult  = null;
              _reverseCode = null;
              _codeError   = "";
            }),
          ),

          const SizedBox(height: 14),

          if (!_codeReverse) ...[
            _field(
              controller: _codeCtrl,
              label: "CÓDIGO (2-3 DÍGITOS)",
              hint: "Ej: 104, 473, 221",
              suffix: "",
              keyboardType: TextInputType.number,
              formatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
            ),
            // Tolerancia
            _sectionLabel("TOLERANCIA"),
            Container(
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButton<String>(
                value: _selectedTol,
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: _card,
                iconEnabledColor: _accent,
                style: const TextStyle(color: _textPrimary, fontSize: 14),
                items: CapacitorCalculator.toleranceCodes.entries.map((e) {
                  return DropdownMenuItem(
                    value: e.key,
                    child: Text("${e.key}  —  ${e.value}"),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedTol = v!),
              ),
            ),
          ] else ...[
            _field(
              controller: _reverseCtrl,
              label: "VALOR DE CAPACITANCIA",
              hint: "Ej: 100nF, 4.7µF, 220pF, 0.1uF",
              suffix: "",
            ),
          ],

          const SizedBox(height: 14),
          _calcButton("Calcular", _calcCode),
          const SizedBox(height: 14),

          if (_codeError.isNotEmpty) _errorCard(_codeError),

          if (_codeResult != null) ...[
            if (!_codeReverse)
              _mainResultCard(
                label: "Capacitancia",
                value: CapacitorCalculator.formatCapacitance(_codeResult!.picofarads),
              )
            else ...[
              _mainResultCard(label: "Código EIA", value: _reverseCode ?? "—"),
            ],
            const SizedBox(height: 10),
            // Tabla de equivalencias
            _equivalenceGrid(_codeResult!),
            const SizedBox(height: 10),
            // Tolerancia seleccionada
            if (!_codeReverse)
              _infoChip("Tolerancia ${_selectedTol}:  "
                  "${CapacitorCalculator.toleranceCodes[_selectedTol] ?? ''}"),
          ],
        ],
      ),
    );
  }

  Widget _equivalenceGrid(CapacitorCodeResult r) {
    final items = [
      _DetailItem("Picofaradios",  "${CapacitorCalculator.trimValue(r.picofarads)} pF"),
      _DetailItem("Nanofaradios",  "${CapacitorCalculator.trimValue(r.nanofarads)} nF"),
      _DetailItem("Microfaradios", "${CapacitorCalculator.trimValue(r.microfarads)} µF"),
      _DetailItem("Milifaradios",  "${CapacitorCalculator.trimValue(r.millifarads)} mF"),
    ];
    return _detailsGrid(items);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TAB 2 — CONVERSIÓN
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildConvTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel("VALOR"),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: _bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _border),
                  ),
                  child: TextField(
                    controller: _convCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: _textPrimary, fontSize: 15),
                    cursorColor: _accent,
                    onChanged: (_) => _calcConv(),
                    decoration: const InputDecoration(
                      hintText: "Ej: 100, 4.7, 0.1",
                      hintStyle: TextStyle(color: Colors.white24),
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                decoration: BoxDecoration(
                  color: _bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: DropdownButton<String>(
                  value: _convUnit,
                  underline: const SizedBox(),
                  dropdownColor: _card,
                  iconEnabledColor: _accent,
                  style: const TextStyle(color: _accent, fontSize: 14, fontWeight: FontWeight.w600),
                  items: ["pF", "nF", "µF", "mF", "F"].map((u) =>
                      DropdownMenuItem(value: u, child: Text(u))).toList(),
                  onChanged: (v) {
                    setState(() => _convUnit = v!);
                    _calcConv();
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (_convResult != null) ...[
            _convRow("Picofaradios",  _convResult!.pF,  "pF"),
            _convRow("Nanofaradios",  _convResult!.nF,  "nF"),
            _convRow("Microfaradios", _convResult!.uF,  "µF"),
            _convRow("Milifaradios",  _convResult!.mF,  "mF"),
            _convRow("Faradios",      _convResult!.F,   "F"),
          ] else
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text("Ingresa un valor para convertir",
                    style: TextStyle(color: Colors.white24, fontSize: 14)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _convRow(String label, double value, String unit) {
    final isActive = _convUnit == unit;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isActive ? _accent.withOpacity(0.08) : _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? _accent.withOpacity(0.4) : Colors.white12,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: isActive ? _accent : _textSec,
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
          Text(
            "${CapacitorCalculator.trimValue(value)} $unit",
            style: TextStyle(
                color: isActive ? _accent : _textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TAB 3 — RC
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildRCTab() {
    final r = _rcResult;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Gráfica RC ──────────────────────────────────────────────────────
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CustomPaint(
                painter: _RCCurvePainter(
                  markerX: _curveMarkerX,
                  markerY: _curveMarkerY,
                  tau: r?.tau,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // ── Selector de modo ─────────────────────────────────────────────────
          _sectionLabel("CALCULAR"),
          _segmented(
            options: const ["Constante τ", "V(t)", "t para Vx"],
            selected: _rcMode,
            onTap: (i) => setState(() {
              _rcMode   = i;
              _rcResult = null;
              _rcError  = "";
              _curveMarkerX = null;
              _curveMarkerY = null;
            }),
          ),

          const SizedBox(height: 14),

          // Campos comunes
          _field(controller: _rcRCtrl, label: "RESISTENCIA", hint: "Ej: 10k, 4.7k, 1M", suffix: "Ω"),
          _field(controller: _rcCCtrl, label: "CAPACITANCIA", hint: "Ej: 100nF, 10µF, 470pF", suffix: "F"),

          // Campos específicos por modo
          if (_rcMode == 1 || _rcMode == 2)
            _field(controller: _rcVinCtrl, label: "TENSIÓN DE ENTRADA (Vin)", hint: "Ej: 5, 12, 3.3", suffix: "V"),
          if (_rcMode == 1)
            _field(controller: _rcTCtrl, label: "TIEMPO (t)", hint: "Ej: 5ms, 100µs, 0.5s", suffix: ""),
          if (_rcMode == 2)
            _field(controller: _rcVxCtrl, label: "TENSIÓN OBJETIVO (Vx)", hint: "Ej: 3.3, 2.5", suffix: "V"),

          _calcButton("Calcular", _calcRC),

          const SizedBox(height: 14),

          if (_rcError.isNotEmpty) _errorCard(_rcError),

          if (r != null) ...[
            // Resultado principal
            if (_rcMode == 0)
              _mainResultCard(label: "Constante de tiempo τ",
                  value: CapacitorCalculator.formatTime(r.tau))
            else if (_rcMode == 1 && r.vAtTime != null)
              _mainResultCard(label: "V(t)",
                  value: CapacitorCalculator.formatV(r.vAtTime!))
            else if (_rcMode == 2 && r.timeForV != null)
              _mainResultCard(label: "Tiempo para alcanzar Vx",
                  value: CapacitorCalculator.formatTime(r.timeForV!)),

            const SizedBox(height: 10),

            _detailsGrid([
              _DetailItem("τ (tau)",          CapacitorCalculator.formatTime(r.tau)),
              _DetailItem("Frec. de corte",   CapacitorCalculator.formatFreq(r.fc)),
              _DetailItem("Tiempo a 63.2%",   CapacitorCalculator.formatTime(r.t63)),
              _DetailItem("Tiempo a 99.3% (5τ)", CapacitorCalculator.formatTime(r.t99)),
            ]),
          ],
        ],
      ),
    );
  }

  // ─── WIDGETS COMPARTIDOS ──────────────────────────────────────────────────

  Widget _sectionLabel(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(
                color: _textSec, fontSize: 11,
                letterSpacing: 1.5, fontWeight: FontWeight.w600)),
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
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? _accent.withOpacity(0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: active
                      ? Border.all(color: _accent.withOpacity(0.5))
                      : Border.all(color: Colors.transparent),
                ),
                child: Text(options[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: active ? _accent : _textSec,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    )),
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
    required String hint,
    required String suffix,
    TextInputType keyboardType = const TextInputType.numberWithOptions(decimal: true),
    List<TextInputFormatter>? formatters,
    int? maxLength,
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
              keyboardType: keyboardType,
              style: const TextStyle(color: _textPrimary, fontSize: 15),
              cursorColor: _accent,
              maxLength: maxLength,
              inputFormatters: formatters ??
                  [FilteringTextInputFormatter.allow(
                      RegExp(r'[\d.,kKmMgGuUµnNoOpPfFrR]'))],
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                border: InputBorder.none,
                counterText: "",
                suffixText: suffix.isEmpty ? null : suffix,
                suffixStyle: const TextStyle(color: _accent, fontSize: 14),
              ),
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      );

  Widget _mainResultCard({required String label, required String value}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accent.withOpacity(0.30)),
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
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
            ),
          ],
        ),
      );

  Widget _infoChip(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.withOpacity(0.28)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.amber, size: 16),
            const SizedBox(width: 8),
            Text(text,
                style: const TextStyle(color: Colors.amber, fontSize: 13)),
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
                      color: _textSec, fontSize: 11, letterSpacing: 1.0)),
              const SizedBox(height: 4),
              Text(item.value,
                  style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 14,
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
// CURVA RC — CustomPainter
// ═══════════════════════════════════════════════════════════════════════════════
class _RCCurvePainter extends CustomPainter {
  final double? markerX; // 0..1
  final double? markerY;
  final double? tau;     // en segundos, para etiquetas

  const _RCCurvePainter({this.markerX, this.markerY, this.tau});

  @override
  void paint(Canvas canvas, Size size) {
    final double padL = 36, padR = 16, padT = 12, padB = 28;
    final double plotW = size.width  - padL - padR;
    final double plotH = size.height - padT - padB;

    // ── Ejes ─────────────────────────────────────────────────────────────────
    final axisPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1.0;

    // Eje X
    canvas.drawLine(
        Offset(padL, size.height - padB),
        Offset(size.width - padR, size.height - padB),
        axisPaint);
    // Eje Y
    canvas.drawLine(
        Offset(padL, padT),
        Offset(padL, size.height - padB),
        axisPaint);

    // ── Líneas de cuadrícula en τ 1..5 ───────────────────────────────────────
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.8;

    for (int i = 1; i <= 5; i++) {
      final double x = padL + (i / 5) * plotW;
      canvas.drawLine(Offset(x, padT), Offset(x, size.height - padB), gridPaint);

      // Etiqueta τ
      _drawText(canvas, "${i}τ",
          Offset(x - 8, size.height - padB + 6),
          color: Colors.white24, fontSize: 9);
    }

    // Línea horizontal 63.2% (1τ)
    final double y63 = padT + plotH * (1 - (1 - exp(-1)));
    canvas.drawLine(Offset(padL, y63), Offset(size.width - padR, y63),
        Paint()..color = Colors.white.withOpacity(0.06)..strokeWidth = 0.8);
    _drawText(canvas, "63%", Offset(2, y63 - 6), color: Colors.white24, fontSize: 8);

    // Línea horizontal 100% (Vin)
    final double yVin = padT;
    _drawText(canvas, "Vin", Offset(2, yVin - 2), color: Colors.white24, fontSize: 8);

    // ── Curva RC ──────────────────────────────────────────────────────────────
    final points = CapacitorCalculator.rcCurvePoints();
    final path = Path();
    bool first = true;

    for (final p in points) {
      final double px = padL + p.dx * plotW;
      final double py = padT + (1 - p.dy) * plotH;
      if (first) {
        path.moveTo(px, py);
        first = false;
      } else {
        path.lineTo(px, py);
      }
    }

    // Relleno bajo la curva
    final fillPath = Path.from(path)
      ..lineTo(padL + plotW, size.height - padB)
      ..lineTo(padL, size.height - padB)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.cyanAccent.withOpacity(0.15),
            Colors.cyanAccent.withOpacity(0.01),
          ],
        ).createShader(Rect.fromLTWH(padL, padT, plotW, plotH)),
    );

    // Línea de la curva
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.cyanAccent
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // ── Marcador de punto consultado ──────────────────────────────────────────
    if (markerX != null && markerY != null) {
      final double mx = padL + markerX! * plotW;
      final double my = padT + (1 - markerY!) * plotH;

      // Líneas punteadas al eje
      final dashPaint = Paint()
        ..color = Colors.cyanAccent.withOpacity(0.5)
        ..strokeWidth = 1.0;
      _drawDashedLine(canvas, Offset(mx, my), Offset(mx, size.height - padB), dashPaint);
      _drawDashedLine(canvas, Offset(padL, my), Offset(mx, my), dashPaint);

      // Círculo del punto
      canvas.drawCircle(Offset(mx, my), 5,
          Paint()..color = Colors.cyanAccent);
      canvas.drawCircle(Offset(mx, my), 5,
          Paint()
            ..color = Colors.black
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const double dashLen = 4.0;
    const double gapLen  = 3.0;
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final len = sqrt(dx * dx + dy * dy);
    final ux = dx / len;
    final uy = dy / len;
    double drawn = 0;
    bool drawing = true;
    while (drawn < len) {
      final segLen = drawing ? dashLen : gapLen;
      final end = (drawn + segLen).clamp(0.0, len);
      if (drawing) {
        canvas.drawLine(
          Offset(p1.dx + ux * drawn, p1.dy + uy * drawn),
          Offset(p1.dx + ux * end,   p1.dy + uy * end),
          paint,
        );
      }
      drawn += segLen;
      drawing = !drawing;
    }
  }

  void _drawText(Canvas canvas, String text, Offset pos,
      {Color color = Colors.white54, double fontSize = 10}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(color: color, fontSize: fontSize)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _RCCurvePainter old) =>
      old.markerX != markerX ||
      old.markerY != markerY ||
      old.tau != tau;
}