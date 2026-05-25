import 'package:flutter/material.dart';

class FormulasScreen extends StatefulWidget {
  const FormulasScreen({super.key});

  @override
  State<FormulasScreen> createState() => _FormulasScreenState();
}

class _FormulasScreenState extends State<FormulasScreen> {
  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF161B22);

  final List<bool> _expanded = [false, false, false, false];

  final List<_FormulaCategory> _categories = [
    _FormulaCategory(
      title: 'Ley de Ohm / Potencia',
      icon: Icons.bolt,
      formulas: [
        _Formula(
          expression: 'V = I × R',
          variables: [
            _Variable('V', 'Voltaje', 'V (Voltios)'),
            _Variable('I', 'Corriente', 'A (Amperios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'I = V / R',
          variables: [
            _Variable('I', 'Corriente', 'A (Amperios)'),
            _Variable('V', 'Voltaje', 'V (Voltios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'R = V / I',
          variables: [
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
            _Variable('V', 'Voltaje', 'V (Voltios)'),
            _Variable('I', 'Corriente', 'A (Amperios)'),
          ],
        ),
        _Formula(
          expression: 'P = V × I',
          variables: [
            _Variable('P', 'Potencia', 'W (Vatios)'),
            _Variable('V', 'Voltaje', 'V (Voltios)'),
            _Variable('I', 'Corriente', 'A (Amperios)'),
          ],
        ),
        _Formula(
          expression: 'P = I² × R',
          variables: [
            _Variable('P', 'Potencia', 'W (Vatios)'),
            _Variable('I', 'Corriente', 'A (Amperios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'P = V² / R',
          variables: [
            _Variable('P', 'Potencia', 'W (Vatios)'),
            _Variable('V', 'Voltaje', 'V (Voltios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
      ],
    ),
    _FormulaCategory(
      title: 'Divisores de Voltaje y Corriente',
      icon: Icons.call_split,
      formulas: [
        _Formula(
          expression: 'Vout = Vin × R2 / (R1 + R2)',
          variables: [
            _Variable('Vout', 'Voltaje de salida', 'V (Voltios)'),
            _Variable('Vin', 'Voltaje de entrada', 'V (Voltios)'),
            _Variable('R1', 'Resistencia superior', 'Ω (Ohmios)'),
            _Variable('R2', 'Resistencia inferior', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'I1 = It × R2 / (R1 + R2)',
          variables: [
            _Variable('I1', 'Corriente en R1', 'A (Amperios)'),
            _Variable('It', 'Corriente total', 'A (Amperios)'),
            _Variable('R1', 'Resistencia 1', 'Ω (Ohmios)'),
            _Variable('R2', 'Resistencia 2', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'I2 = It × R1 / (R1 + R2)',
          variables: [
            _Variable('I2', 'Corriente en R2', 'A (Amperios)'),
            _Variable('It', 'Corriente total', 'A (Amperios)'),
            _Variable('R1', 'Resistencia 1', 'Ω (Ohmios)'),
            _Variable('R2', 'Resistencia 2', 'Ω (Ohmios)'),
          ],
        ),
      ],
    ),
    _FormulaCategory(
      title: 'Resistencias',
      icon: Icons.memory,
      formulas: [
        _Formula(
          expression: 'Rs = R1 + R2 + ... + Rn',
          variables: [
            _Variable('Rs', 'Resistencia total en serie', 'Ω (Ohmios)'),
            _Variable('R1...Rn', 'Resistencias individuales', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: '1/Rp = 1/R1 + 1/R2 + ... + 1/Rn',
          variables: [
            _Variable('Rp', 'Resistencia total en paralelo', 'Ω (Ohmios)'),
            _Variable('R1...Rn', 'Resistencias individuales', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'Rp = (R1 × R2) / (R1 + R2)',
          variables: [
            _Variable('Rp', 'Resistencia paralelo (2 R)', 'Ω (Ohmios)'),
            _Variable('R1', 'Resistencia 1', 'Ω (Ohmios)'),
            _Variable('R2', 'Resistencia 2', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'P = I² × R',
          variables: [
            _Variable('P', 'Potencia disipada', 'W (Vatios)'),
            _Variable('I', 'Corriente', 'A (Amperios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'P = V² / R',
          variables: [
            _Variable('P', 'Potencia disipada', 'W (Vatios)'),
            _Variable('V', 'Voltaje en la resistencia', 'V (Voltios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
      ],
    ),
    _FormulaCategory(
      title: 'Impedancia',
      icon: Icons.waves,
      formulas: [
        _Formula(
          expression: 'Xc = 1 / (2π × f × C)',
          variables: [
            _Variable('Xc', 'Reactancia capacitiva', 'Ω (Ohmios)'),
            _Variable('f', 'Frecuencia', 'Hz (Hertz)'),
            _Variable('C', 'Capacitancia', 'F (Faradios)'),
          ],
        ),
        _Formula(
          expression: 'Xl = 2π × f × L',
          variables: [
            _Variable('Xl', 'Reactancia inductiva', 'Ω (Ohmios)'),
            _Variable('f', 'Frecuencia', 'Hz (Hertz)'),
            _Variable('L', 'Inductancia', 'H (Henrios)'),
          ],
        ),
        _Formula(
          expression: 'Z_RC = √(R² + Xc²)',
          variables: [
            _Variable('Z', 'Impedancia total', 'Ω (Ohmios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
            _Variable('Xc', 'Reactancia capacitiva', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'Z_RL = √(R² + Xl²)',
          variables: [
            _Variable('Z', 'Impedancia total', 'Ω (Ohmios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
            _Variable('Xl', 'Reactancia inductiva', 'Ω (Ohmios)'),
          ],
        ),
        _Formula(
          expression: 'φ = arctan(X / R)',
          variables: [
            _Variable('φ', 'Ángulo de fase', '° (Grados)'),
            _Variable('X', 'Reactancia (Xc o Xl)', 'Ω (Ohmios)'),
            _Variable('R', 'Resistencia', 'Ω (Ohmios)'),
          ],
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Fórmulas'),
        centerTitle: true,
        backgroundColor: _cardColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isOpen = _expanded[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isOpen
                    ? Colors.cyanAccent.withOpacity(0.4)
                    : Colors.white12,
              ),
            ),
            child: Column(
              children: [
                // Header
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _expanded[index] = !isOpen),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    child: Row(
                      children: [
                        Icon(category.icon,
                            color: Colors.cyanAccent, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            category.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${category.formulas.length}',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 13),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: isOpen ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),

                // Fórmulas expandidas
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    children: [
                      const Divider(color: Colors.white12, height: 1),
                      ...category.formulas.asMap().entries.map((entry) {
                        final i = entry.key;
                        final formula = entry.value;
                        final isLast = i == category.formulas.length - 1;
                        return _buildFormulaItem(formula, isLast);
                      }),
                    ],
                  ),
                  crossFadeState: isOpen
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 250),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormulaItem(_Formula formula, bool isLast) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Expresión principal
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
            ),
            child: Text(
              formula.expression,
              style: const TextStyle(
                color: Colors.cyanAccent,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Variables
          ...formula.variables.map((v) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 36,
                      child: Text(
                        v.symbol,
                        style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const Text('→  ',
                        style: TextStyle(
                            color: Colors.white38, fontSize: 13)),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: v.name,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            TextSpan(
                              text: '  ${v.unit}',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ─── Modelos ─────────────────────────────────────────────────────────────────

class _FormulaCategory {
  final String title;
  final IconData icon;
  final List<_Formula> formulas;
  _FormulaCategory(
      {required this.title, required this.icon, required this.formulas});
}

class _Formula {
  final String expression;
  final List<_Variable> variables;
  _Formula({required this.expression, required this.variables});
}

class _Variable {
  final String symbol;
  final String name;
  final String unit;
  _Variable(this.symbol, this.name, this.unit);
}