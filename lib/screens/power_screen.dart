import 'package:flutter/material.dart';

class PowerScreen extends StatefulWidget {
  const PowerScreen({super.key});

  @override
  State<PowerScreen> createState() => _PowerScreenState();
}

class _PowerScreenState extends State<PowerScreen> {
  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF161B22);

  // Qué variable calcular
  String _solving = 'P'; // P, V, I, R

  final _ctrl1 = TextEditingController();
  final _ctrl2 = TextEditingController();

  double? _result;
  String? _errorMsg;

  @override
  void dispose() {
    _ctrl1.dispose();
    _ctrl2.dispose();
    super.dispose();
  }

  // Configuración según qué se calcula
  Map<String, dynamic> get _config => {
        'P': {
          'formula': 'P = V × I',
          'alt1': 'P = V² / R',
          'alt2': 'P = I² × R',
          'label1': 'Voltaje (V)',
          'label2': 'Corriente (I)',
          'hint1': 'ej. 12',
          'hint2': 'ej. 2',
          'suffix1': 'V',
          'suffix2': 'A',
          'unit': 'W',
          'icon': Icons.flash_on,
        },
        'V': {
          'formula': 'V = P / I',
          'alt1': 'V = √(P × R)',
          'alt2': 'V = I × R',
          'label1': 'Potencia (P)',
          'label2': 'Corriente (I)',
          'hint1': 'ej. 60',
          'hint2': 'ej. 5',
          'suffix1': 'W',
          'suffix2': 'A',
          'unit': 'V',
          'icon': Icons.electric_bolt,
        },
        'I': {
          'formula': 'I = P / V',
          'alt1': 'I = V / R',
          'alt2': 'I = √(P / R)',
          'label1': 'Potencia (P)',
          'label2': 'Voltaje (V)',
          'hint1': 'ej. 100',
          'hint2': 'ej. 220',
          'suffix1': 'W',
          'suffix2': 'V',
          'unit': 'A',
          'icon': Icons.moving,
        },
        'R': {
          'formula': 'R = V² / P',
          'alt1': 'R = V / I',
          'alt2': 'R = P / I²',
          'label1': 'Voltaje (V)',
          'label2': 'Potencia (P)',
          'hint1': 'ej. 12',
          'hint2': 'ej. 24',
          'suffix1': 'V',
          'suffix2': 'W',
          'unit': 'Ω',
          'icon': Icons.memory,
        },
      };

  void _calculate() {
    setState(() {
      _errorMsg = null;
      _result = null;
    });

    final a = double.tryParse(_ctrl1.text);
    final b = double.tryParse(_ctrl2.text);

    if (a == null || b == null) {
      setState(() => _errorMsg = 'Completa ambos campos.');
      return;
    }
    if (a <= 0 || b <= 0) {
      setState(() => _errorMsg = 'Los valores deben ser mayores a 0.');
      return;
    }

    double res;
    switch (_solving) {
      case 'P':
        res = a * b; // P = V × I
        break;
      case 'V':
        res = a / b; // V = P / I
        break;
      case 'I':
        res = a / b; // I = P / V
        break;
      case 'R':
        res = (a * a) / b; // R = V² / P
        break;
      default:
        return;
    }

    setState(() => _result = res);
  }

  String _formatResult(double val, String unit) {
    if (unit == 'W') {
      if (val >= 1000) return '${(val / 1000).toStringAsFixed(3)} kW';
      if (val < 1) return '${(val * 1000).toStringAsFixed(2)} mW';
      return '${val.toStringAsFixed(3)} W';
    }
    if (unit == 'A') {
      if (val < 0.001) return '${(val * 1000000).toStringAsFixed(2)} µA';
      if (val < 1) return '${(val * 1000).toStringAsFixed(2)} mA';
      return '${val.toStringAsFixed(3)} A';
    }
    if (unit == 'V') {
      if (val < 0.001) return '${(val * 1000).toStringAsFixed(2)} mV';
      if (val >= 1000) return '${(val / 1000).toStringAsFixed(3)} kV';
      return '${val.toStringAsFixed(3)} V';
    }
    if (unit == 'Ω') {
      if (val >= 1000000) return '${(val / 1000000).toStringAsFixed(2)} MΩ';
      if (val >= 1000) return '${(val / 1000).toStringAsFixed(2)} kΩ';
      return '${val.toStringAsFixed(2)} Ω';
    }
    return val.toStringAsFixed(3);
  }

  Widget _buildSolverSelector() {
    const options = [
      {'key': 'P', 'label': 'Potencia', 'sym': 'P'},
      {'key': 'V', 'label': 'Voltaje', 'sym': 'V'},
      {'key': 'I', 'label': 'Corriente', 'sym': 'I'},
      {'key': 'R', 'label': 'Resistencia', 'sym': 'R'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Calcular:',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 10),
        Row(
          children: options.map((opt) {
            final selected = _solving == opt['key'];
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _solving = opt['key']!;
                  _ctrl1.clear();
                  _ctrl2.clear();
                  _result = null;
                  _errorMsg = null;
                }),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.cyanAccent.withOpacity(0.15)
                        : Colors.transparent,
                    border: Border.all(
                      color:
                          selected ? Colors.cyanAccent : Colors.white24,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        opt['sym']!,
                        style: TextStyle(
                          color: selected
                              ? Colors.cyanAccent
                              : Colors.white54,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        opt['label']!,
                        style: TextStyle(
                          color: selected
                              ? Colors.cyanAccent.withOpacity(0.8)
                              : Colors.white38,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInput(
      String label, TextEditingController ctrl, String hint, String suffix) {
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

  Widget _buildFormulaChip(String formula) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.cyanAccent.withOpacity(0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
      ),
      child: Text(
        formula,
        style: const TextStyle(
          color: Colors.cyanAccent,
          fontSize: 12,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _config[_solving]!;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Power Calculator'),
        centerTitle: true,
        backgroundColor: _cardColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selector de variable
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _buildSolverSelector(),
            ),

            const SizedBox(height: 14),

            // Fórmulas relacionadas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fórmulas relacionadas',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFormulaChip(cfg['formula']),
                      _buildFormulaChip(cfg['alt1']),
                      _buildFormulaChip(cfg['alt2']),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Inputs
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Valores conocidos',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildInput(
                    cfg['label1'],
                    _ctrl1,
                    cfg['hint1'],
                    cfg['suffix1'],
                  ),
                  _buildInput(
                    cfg['label2'],
                    _ctrl2,
                    cfg['hint2'],
                    cfg['suffix2'],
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
                      child: Text(
                        _errorMsg!,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Resultado
            if (_result != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.cyanAccent.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(cfg['icon'] as IconData,
                        color: Colors.cyanAccent, size: 32),
                    const SizedBox(height: 12),
                    Text(
                      _formatResult(_result!, cfg['unit']),
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cfg['formula'],
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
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