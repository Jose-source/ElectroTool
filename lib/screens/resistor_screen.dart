// lib/screens/resistor_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/resistor_calculator.dart';
import '../widgets/resistor_view.dart';

class ResistorScreen extends StatefulWidget {
  const ResistorScreen({super.key});

  @override
  State<ResistorScreen> createState() => _ResistorScreenState();
}

class _ResistorScreenState extends State<ResistorScreen>
    with SingleTickerProviderStateMixin {
  // ─── Modo ────────────────────────────────────────────────────────────────────
  bool _fiveBand = false;
  bool _reverseMode = false;

  // ─── Modo directo: bandas seleccionadas ─────────────────────────────────────
  String _b1 = "Marrón";
  String _b2 = "Negro";
  String _b3 = "Rojo";      // dígito 3 en modo 5 bandas / multiplicador en 4
  String _b4 = "Naranja";   // multiplicador en 5 bandas / tolerancia en 4
  String _b5 = "Dorado";    // tolerancia en 5 bandas

  // ─── Resultado directo ────────────────────────────────────────────────────────
  String _result = "";

  // ─── Modo inverso ────────────────────────────────────────────────────────────
  final TextEditingController _reverseController = TextEditingController();
  String _reverseResult = "";
  String _reverseError = "";
  // Bandas encontradas en modo inverso (para actualizar el ResistorView)
  String _rb1 = "Negro";
  String _rb2 = "Negro";
  String _rb3 = "Negro";
  String _rb4 = "Negro";
  String _rb5 = "Dorado";

  // ─── Tab controller ───────────────────────────────────────────────────────────
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _reverseMode = _tabController.index == 1;
      });
    });
    _calculateDirect();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _reverseController.dispose();
    super.dispose();
  }

  // ─── Colores ─────────────────────────────────────────────────────────────────
  Color _toColor(String name) {
    final hex = ResistorCalculator.colorHex[name];
    if (hex == null) return Colors.transparent;
    return Color(hex);
  }

  List<Color> get _currentBands {
    if (_reverseMode) {
      return _fiveBand
          ? [_toColor(_rb1), _toColor(_rb2), _toColor(_rb3), _toColor(_rb4), _toColor(_rb5)]
          : [_toColor(_rb1), _toColor(_rb2), _toColor(_rb3), _toColor(_rb4)];
    }
    return _fiveBand
        ? [_toColor(_b1), _toColor(_b2), _toColor(_b3), _toColor(_b4), _toColor(_b5)]
        : [_toColor(_b1), _toColor(_b2), _toColor(_b3), _toColor(_b5)];
  }

  // ─── Lógica directa ──────────────────────────────────────────────────────────
  void _calculateDirect() {
    setState(() {
      if (_fiveBand) {
        _result = ResistorCalculator.calculate5(
          band1: _b1,
          band2: _b2,
          band3: _b3,
          band4: _b4,
          band5: _b5,
        );
      } else {
        _result = ResistorCalculator.calculate(
          band1: _b1,
          band2: _b2,
          band3: _b3,
          band4: _b5, // en 4 bandas, b5 es la tolerancia
        );
      }
    });
  }

  // ─── Lógica inversa ──────────────────────────────────────────────────────────
  void _calculateReverse() {
    final input = _reverseController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _reverseError = "Ingresa un valor de resistencia";
        _reverseResult = "";
      });
      return;
    }

    final double? ohms = ResistorCalculator.parseInput(input);
    if (ohms == null || ohms < 0) {
      setState(() {
        _reverseError = "Valor no reconocido. Usa formatos como: 4.7k, 10K, 2.2M, 330";
        _reverseResult = "";
      });
      return;
    }

    final Map<String, String>? bands = _fiveBand
        ? ResistorCalculator.reverseLookup5(ohms)
        : ResistorCalculator.reverseLookup4(ohms);

    if (bands == null) {
      setState(() {
        _reverseError = "No se encontró combinación de bandas";
        _reverseResult = "";
      });
      return;
    }

    setState(() {
      _reverseError = "";
      _rb1 = bands["band1"]!;
      _rb2 = bands["band2"]!;
      _rb3 = bands["band3"]!;
      _rb4 = bands["band4"]!;
      if (_fiveBand) _rb5 = bands["band5"]!;

      final value = ResistorCalculator.formatValue(ohms);
      _reverseResult = _fiveBand
          ? "Banda 1: $_rb1 · Banda 2: $_rb2 · Dígito 3: $_rb3\nMult: $_rb4 · Tol: $_rb5\n= $value"
          : "Banda 1: $_rb1 · Banda 2: $_rb2\nMult: $_rb3 · Tol: $_rb4\n= $value";
    });
  }

  // ─── Widgets helpers ─────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6, top: 4),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _bandDropdown({
    required String label,
    required String value,
    required List<String> options,
    required void Function(String?) onChanged,
    Map<String, dynamic>? valueMap, // para mostrar el valor numérico
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(label),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF161B22),
            iconEnabledColor: Colors.cyanAccent,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            items: options.map((color) {
              final suffix = valueMap != null && valueMap.containsKey(color)
                  ? "  →  ${valueMap[color]}"
                  : "";
              return DropdownMenuItem<String>(
                value: color,
                child: Row(
                  children: [
                    // Círculo de color
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: _toColor(color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color == "Blanco" || color == "Amarillo"
                              ? Colors.white38
                              : Colors.transparent,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _toColor(color).withOpacity(0.5),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "$color$suffix",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _resultCard(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.cyanAccent.withOpacity(0.30),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      );

  Widget _errorCard(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.withOpacity(0.40)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ),
          ],
        ),
      );

  // ─── BUILD ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Listas de colores disponibles según cada rol
    final digitsKeys = ResistorCalculator.digits.keys.toList();
    final multiplierKeys = ResistorCalculator.multipliers.keys.toList();
    final toleranceKeys = ResistorCalculator.tolerance.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        centerTitle: true,
        title: const Text(
          "Código de Colores",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.cyanAccent,
          labelColor: Colors.cyanAccent,
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(text: "COLOR → VALOR"),
            Tab(text: "VALOR → COLOR"),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Toggle 4/5 bandas ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("4 bandas",
                    style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(width: 10),
                Switch(
                  value: _fiveBand,
                  activeColor: Colors.cyanAccent,
                  inactiveTrackColor: Colors.white12,
                  onChanged: (v) {
                    setState(() {
                      _fiveBand = v;
                      if (!_reverseMode) _calculateDirect();
                    });
                  },
                ),
                const SizedBox(width: 10),
                const Text("5 bandas",
                    style: TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),

          // ── Resistor animado ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: ResistorView(
              bands: _currentBands,
              fiveBand: _fiveBand,
            ),
          ),

          // ── Contenido por tab ──────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // ────────────────── TAB 1: DIRECTO ──────────────────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bandDropdown(
                        label: "BANDA 1  —  PRIMER DÍGITO",
                        value: _b1,
                        options: digitsKeys,
                        valueMap: ResistorCalculator.digits,
                        onChanged: (v) {
                          setState(() => _b1 = v!);
                          _calculateDirect();
                        },
                      ),
                      _bandDropdown(
                        label: "BANDA 2  —  SEGUNDO DÍGITO",
                        value: _b2,
                        options: digitsKeys,
                        valueMap: ResistorCalculator.digits,
                        onChanged: (v) {
                          setState(() => _b2 = v!);
                          _calculateDirect();
                        },
                      ),
                      if (_fiveBand)
                        _bandDropdown(
                          label: "BANDA 3  —  TERCER DÍGITO",
                          value: _b3,
                          options: digitsKeys,
                          valueMap: ResistorCalculator.digits,
                          onChanged: (v) {
                            setState(() => _b3 = v!);
                            _calculateDirect();
                          },
                        ),
                      _bandDropdown(
                        label: _fiveBand
                            ? "BANDA 4  —  MULTIPLICADOR"
                            : "BANDA 3  —  MULTIPLICADOR",
                        value: _fiveBand ? _b4 : _b3,
                        options: multiplierKeys,
                        valueMap: {
                          for (final e in ResistorCalculator.multipliers.entries)
                            e.key: "×${ResistorCalculator.formatValue(e.value)}"
                                .replaceAll(" Ω", "")
                        },
                        onChanged: (v) {
                          setState(() => _fiveBand ? _b4 = v! : _b3 = v!);
                          _calculateDirect();
                        },
                      ),
                      _bandDropdown(
                        label: _fiveBand
                            ? "BANDA 5  —  TOLERANCIA"
                            : "BANDA 4  —  TOLERANCIA",
                        value: _b5,
                        options: toleranceKeys,
                        valueMap: ResistorCalculator.tolerance,
                        onChanged: (v) {
                          setState(() => _b5 = v!);
                          _calculateDirect();
                        },
                      ),
                      const SizedBox(height: 6),
                      if (_result.isNotEmpty) _resultCard(_result),
                    ],
                  ),
                ),

                // ────────────────── TAB 2: INVERSO ──────────────────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel("VALOR DE RESISTENCIA"),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D1117),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: TextField(
                          controller: _reverseController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                          cursorColor: Colors.cyanAccent,
                          decoration: const InputDecoration(
                            hintText: "Ej: 4.7k, 10K, 2.2M, 330",
                            hintStyle: TextStyle(color: Colors.white38),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            border: InputBorder.none,
                            suffixText: "Ω",
                            suffixStyle: TextStyle(
                                color: Colors.cyanAccent, fontSize: 16),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[\d.,kKmMgGoOrR]'),
                            ),
                          ],
                          onChanged: (_) => _calculateReverse(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _calculateReverse,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF161B22),
                            foregroundColor: Colors.cyanAccent,
                            side: const BorderSide(
                                color: Colors.cyanAccent, width: 1),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Buscar combinación de colores",
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_reverseError.isNotEmpty) _errorCard(_reverseError),
                      if (_reverseResult.isNotEmpty) ...[
                        _resultCard(_reverseResult),
                        const SizedBox(height: 16),
                        // Leyenda de colores encontrados
                        _colorLegend(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Leyenda visual de colores en modo inverso ───────────────────────────────
  Widget _colorLegend() {
    final bands = _fiveBand
        ? [_rb1, _rb2, _rb3, _rb4, _rb5]
        : [_rb1, _rb2, _rb3, _rb4];

    final labels = _fiveBand
        ? ["D1", "D2", "D3", "Mult", "Tol"]
        : ["D1", "D2", "Mult", "Tol"];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "BANDAS RESULTANTES",
            style: TextStyle(
              color: Colors.white38,
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(bands.length, (i) {
              final colorName = bands[i];
              final color = _toColor(colorName);
              return Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorName == "Blanco" || colorName == "Amarillo"
                            ? Colors.white38
                            : Colors.white12,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.6),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 10),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    colorName,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}