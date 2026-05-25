// lib/screens/number_screen.dart

import 'package:flutter/material.dart';
import '../utils/number_converter.dart';

const _bg     = Color(0xFF0D1117);
const _card   = Color(0xFF161B22);
const _card2  = Color(0xFF1C2333);
const _accent = Colors.cyanAccent;
const _textPrimary = Colors.white;
const _textSec     = Colors.white54;
const _textDim     = Colors.white24;

class NumberScreen extends StatefulWidget {
  const NumberScreen({super.key});

  @override
  State<NumberScreen> createState() => _NumberScreenState();
}

class _NumberScreenState extends State<NumberScreen> {
  // ─── Estado principal ─────────────────────────────────────────────────────
  int _base   = 16;       // base activa
  String _input = "";     // lo que el usuario ha tecleado
  int?   _value;          // valor entero parseado

  // ─── Complemento ─────────────────────────────────────────────────────────
  int _compBits = 8;
  bool _compExpanded = true;

  // ─── Lógica ───────────────────────────────────────────────────────────────
  bool _logicExpanded = true;
  int _logicBits = 8;
  String _inputA = "";
  String _inputB = "";
  LogicOp _selectedOp = LogicOp.and;
  int _logicBase = 16; // base de entrada de A y B

  // ─── Teclado: layout ──────────────────────────────────────────────────────
  // Filas del teclado (siempre mostramos todos, inactivos aparecen dimmed)
  static const List<List<String>> _keyRows = [
    ['7', '8', '9', 'A', 'B'],
    ['4', '5', '6', 'C', 'D'],
    ['1', '2', '3', 'E', 'F'],
    ['0', '±', '00', '⌫', 'C'],
  ];

  // ─── Input handling ───────────────────────────────────────────────────────
  void _onKey(String key) {
    setState(() {
      if (key == 'C') {
        _input = "";
        _value = null;
      } else if (key == '⌫') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
        _value = _input.isEmpty ? null : NumberConverter.parse(_input, _base);
      } else if (key == '00') {
        if (_input.isNotEmpty && NumberConverter.isDigitActive('0', _base)) {
          _input += '00';
          _value = NumberConverter.parse(_input, _base);
        }
      } else if (key == '±') {
        // Ignorar en no-decimal
        if (_base == 10 && _value != null) {
          // Toggle sign: store as two's complement display only
          // We keep unsigned internally; sign is shown in complement section
        }
      } else {
        if (NumberConverter.isDigitActive(key, _base)) {
          // Limitar longitud según base
          final maxLen = _base == 2 ? 32 : _base == 16 ? 8 : 10;
          if (_input.length < maxLen) {
            _input += key;
            _value = NumberConverter.parse(_input, _base);
          }
        }
      }
    });
  }

  void _setBase(int base) {
    setState(() {
      // Convertir valor actual a la nueva base
      final current = _value;
      _base = base;
      if (current != null) {
        _input = NumberConverter.toBase(current, base);
      } else {
        _input = "";
      }
    });
  }

  // ─── Conversiones ─────────────────────────────────────────────────────────
  String _converted(int base) {
    if (_value == null) return "—";
    if (base == 2)  return NumberConverter.formatBinary(_value!);
    if (base == 16) return NumberConverter.formatHex(_value!);
    return NumberConverter.toBase(_value!, base);
  }

  // ─── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        centerTitle: true,
        title: const Text(
          "Conversor de Números",
          style: TextStyle(
              color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 16),
        ),
        iconTheme: const IconThemeData(color: _textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white12),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBaseSelector(),
            const SizedBox(height: 10),
            _buildDisplay(),
            const SizedBox(height: 10),
            _buildConversions(),
            const SizedBox(height: 10),
            _buildKeyboard(),
            const SizedBox(height: 14),
            _buildComplementSection(),
            const SizedBox(height: 10),
            _buildLogicSection(),
          ],
        ),
      ),
    );
  }

  // ─── BASE SELECTOR ────────────────────────────────────────────────────────
  Widget _buildBaseSelector() {
    final bases = [2, 8, 10, 16];
    return Row(
      children: bases.map((b) {
        final active = b == _base;
        return Expanded(
          child: GestureDetector(
            onTap: () => _setBase(b),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: active ? _accent.withOpacity(0.13) : _card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: active ? _accent.withOpacity(0.6) : Colors.white12,
                  width: active ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    NumberConverter.baseName(b),
                    style: TextStyle(
                      color: active ? _accent : _textSec,
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    "base $b",
                    style: TextStyle(
                      color: active ? _accent.withOpacity(0.6) : _textDim,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── DISPLAY ──────────────────────────────────────────────────────────────
  Widget _buildDisplay() {
    final display = _input.isEmpty ? "0" : _input.toUpperCase();
    final prefix  = NumberConverter.basePrefix(_base);
    final hasError = _input.isNotEmpty && _value == null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasError
              ? Colors.redAccent.withOpacity(0.5)
              : _accent.withOpacity(0.25),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Base label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                NumberConverter.baseName(_base),
                style: const TextStyle(
                    color: _accent,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700),
              ),
              if (_value != null)
                Text(
                  "${_value!} dec",
                  style: const TextStyle(color: _textDim, fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // Valor principal
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              "$prefix$display",
              style: TextStyle(
                color: hasError ? Colors.redAccent : _textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w300,
                letterSpacing: 2,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── CONVERSIONES RÁPIDAS ─────────────────────────────────────────────────
  Widget _buildConversions() {
    final otherBases = [2, 8, 10, 16].where((b) => b != _base).toList();
    return Column(
      children: otherBases.map((b) {
        final label = NumberConverter.baseName(b);
        final value = _converted(b);
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _accent.withOpacity(0.2)),
                ),
                child: Text(label,
                    style: const TextStyle(
                        color: _accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: value == "—" ? _textDim : _textPrimary,
                    fontSize: 14,
                    fontFamily: 'monospace',
                    letterSpacing: 1.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Tap para copiar al display
              if (_value != null)
                GestureDetector(
                  onTap: () => _setBase(b),
                  child: const Icon(Icons.north_west_rounded,
                      color: _textDim, size: 16),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ─── TECLADO ──────────────────────────────────────────────────────────────
  Widget _buildKeyboard() {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: _keyRows.map((row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: row.map((key) {
                final isActive = key == '⌫' || key == 'C' || key == '00' || key == '±'
                    ? true
                    : NumberConverter.isDigitActive(key, _base);
                final isControl = key == '⌫' || key == 'C';
                final isSpecial = key == '00' || key == '±';
                final isHex = 'ABCDEF'.contains(key);

                Color keyColor;
                if (isControl) {
                  keyColor = Colors.redAccent.withOpacity(0.15);
                } else if (isSpecial) {
                  keyColor = _accent.withOpacity(0.07);
                } else if (isHex && isActive) {
                  keyColor = Colors.purpleAccent.withOpacity(0.10);
                } else {
                  keyColor = _card2;
                }

                Color textColor;
                if (!isActive) {
                  textColor = Colors.white12;
                } else if (isControl) {
                  textColor = Colors.redAccent;
                } else if (isHex) {
                  textColor = isActive ? Colors.purpleAccent.withOpacity(0.9) : Colors.white12;
                } else {
                  textColor = _textPrimary;
                }

                return Expanded(
                  child: GestureDetector(
                    onTap: isActive ? () => _onKey(key) : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 48,
                      decoration: BoxDecoration(
                        color: keyColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isActive ? Colors.white12 : Colors.white.withOpacity(0.04),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        key,
                        style: TextStyle(
                          color: textColor,
                          fontSize: key.length > 1 ? 11 : 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: isHex ? 'monospace' : null,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── SECCIÓN COMPLEMENTO ─────────────────────────────────────────────────
  Widget _buildComplementSection() {
    final comp = _value != null
        ? NumberConverter.complement(_value!, _compBits)
        : null;

    return _collapsibleSection(
      title: "COMPLEMENTO A 2",
      expanded: _compExpanded,
      onToggle: () => setState(() => _compExpanded = !_compExpanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de bits
          Row(
            children: [8, 16, 32].map((b) {
              final active = b == _compBits;
              return GestureDetector(
                onTap: () => setState(() => _compBits = b),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? _accent.withOpacity(0.12) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active ? _accent.withOpacity(0.5) : Colors.white24,
                    ),
                  ),
                  child: Text(
                    "$b bits",
                    style: TextStyle(
                      color: active ? _accent : _textSec,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          if (comp != null) ...[
            _compRow("Original",  comp.original,   comp.bits, Colors.white70),
            _compRow("C1  (NOT)", comp.complement1, comp.bits, Colors.orangeAccent),
            _compRow("C2  (+1)",  comp.complement2, comp.bits, _accent),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: Colors.white24, size: 14),
                  const SizedBox(width: 8),
                  Text(
                    comp.isNegative
                        ? "Valor con signo: ${comp.signedValue}"
                        : "Positivo en ${comp.bits} bits",
                    style: const TextStyle(color: _textSec, fontSize: 12),
                  ),
                ],
              ),
            ),
          ] else
            _emptyHint("Ingresa un valor en el display"),
        ],
      ),
    );
  }

  Widget _compRow(String label, int value, int bits, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: _textSec, fontSize: 10, letterSpacing: 1.2)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text(
                  NumberConverter.formatBinary(value, bits: bits),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontFamily: 'monospace',
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                NumberConverter.formatHex(value, bits: bits),
                style: TextStyle(
                    color: color.withOpacity(0.7),
                    fontSize: 12,
                    fontFamily: 'monospace'),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 14),
        ],
      ),
    );
  }

  // ─── SECCIÓN LÓGICA ───────────────────────────────────────────────────────
  Widget _buildLogicSection() {
    final vA = NumberConverter.parse(_inputA, _logicBase);
    final vB = NumberConverter.parse(_inputB, _logicBase);

    LogicResult? result;
    if (vA != null && (vB != null || _selectedOp == LogicOp.not)) {
      result = NumberConverter.logicOp(
          vA, vB ?? 0, _selectedOp, _logicBits);
    }

    return _collapsibleSection(
      title: "OPERACIONES LÓGICAS",
      expanded: _logicExpanded,
      onToggle: () => setState(() => _logicExpanded = !_logicExpanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Base de entrada + bits
          Row(
            children: [
              const Text("Base entrada:",
                  style: TextStyle(color: _textSec, fontSize: 12)),
              const SizedBox(width: 8),
              ...[2, 10, 16].map((b) {
                final active = b == _logicBase;
                return GestureDetector(
                  onTap: () => setState(() {
                    _logicBase = b;
                    _inputA = "";
                    _inputB = "";
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: active ? _accent.withOpacity(0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                          color: active ? _accent.withOpacity(0.5) : Colors.white24),
                    ),
                    child: Text(NumberConverter.baseName(b),
                        style: TextStyle(
                            color: active ? _accent : _textSec,
                            fontSize: 11,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
                  ),
                );
              }),
              const Spacer(),
              ...[8, 16, 32].map((b) {
                final active = b == _logicBits;
                return GestureDetector(
                  onTap: () => setState(() => _logicBits = b),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: active ? Colors.purpleAccent.withOpacity(0.10) : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                          color: active ? Colors.purpleAccent.withOpacity(0.5) : Colors.white24),
                    ),
                    child: Text("$b b",
                        style: TextStyle(
                            color: active ? Colors.purpleAccent : _textSec,
                            fontSize: 11,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
                  ),
                );
              }),
            ],
          ),

          const SizedBox(height: 12),

          // Operandos A y B
          Row(
            children: [
              Expanded(
                child: _logicInput(
                  label: "A",
                  value: _inputA,
                  onChanged: (v) => setState(() => _inputA = v),
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _logicInput(
                  label: "B",
                  value: _inputB,
                  onChanged: (v) => setState(() => _inputB = v),
                  color: Colors.purpleAccent,
                  enabled: _selectedOp != LogicOp.not,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Selector de operación
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: LogicOp.values.map((op) {
              final active = op == _selectedOp;
              final label = _opLabel(op);
              return GestureDetector(
                onTap: () => setState(() => _selectedOp = op),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? _accent.withOpacity(0.12) : _card2,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active ? _accent.withOpacity(0.5) : Colors.white12,
                    ),
                  ),
                  child: Text(label,
                      style: TextStyle(
                        color: active ? _accent : _textSec,
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0.5,
                      )),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          // Resultado
          if (result != null) ...[
            _logicResultRow("BIN",
                NumberConverter.formatBinary(result.value, bits: _logicBits),
                _accent),
            _logicResultRow("HEX",
                NumberConverter.formatHex(result.value, bits: _logicBits),
                Colors.purpleAccent),
            _logicResultRow("DEC",
                result.value.toString(),
                Colors.orangeAccent),
          ] else
            _emptyHint("Ingresa valores en A${_selectedOp != LogicOp.not ? ' y B' : ''}"),
        ],
      ),
    );
  }

  Widget _logicInput({
    required String label,
    required String value,
    required void Function(String) onChanged,
    required Color color,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: color.withOpacity(0.8),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5)),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: enabled ? color.withOpacity(0.25) : Colors.white12,
            ),
          ),
          child: TextField(
            enabled: enabled,
            onChanged: onChanged,
            style: TextStyle(
              color: enabled ? _textPrimary : _textDim,
              fontSize: 15,
              fontFamily: 'monospace',
              letterSpacing: 1.5,
            ),
            cursorColor: color,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: enabled ? "0" : "—",
              hintStyle: const TextStyle(color: Colors.white24),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _logicResultRow(String base, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(base,
                style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 13,
                  fontFamily: 'monospace',
                  letterSpacing: 1.3),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ─── SECCIÓN COLAPSABLE ───────────────────────────────────────────────────
  Widget _collapsibleSection({
    required String title,
    required bool expanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius:
                    expanded ? const BorderRadius.vertical(top: Radius.circular(14))
                             : BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: _textSec,
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  AnimatedRotation(
                    turns: expanded ? 0 : -0.25,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.expand_more_rounded,
                        color: _textDim, size: 20),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: child,
            ),
            secondChild: const SizedBox(width: double.infinity),
            crossFadeState: expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }

  Widget _emptyHint(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(text,
              style: const TextStyle(color: _textDim, fontSize: 13)),
        ),
      );

  String _opLabel(LogicOp op) {
    switch (op) {
      case LogicOp.and:  return 'AND';
      case LogicOp.or:   return 'OR';
      case LogicOp.xor:  return 'XOR';
      case LogicOp.not:  return 'NOT';
      case LogicOp.nand: return 'NAND';
      case LogicOp.nor:  return 'NOR';
    }
  }
}