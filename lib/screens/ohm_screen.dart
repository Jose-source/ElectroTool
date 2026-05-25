import 'package:flutter/material.dart';

class OhmScreen extends StatefulWidget {
  const OhmScreen({super.key});

  @override
  State<OhmScreen> createState() => _OhmScreenState();
}

class _OhmScreenState extends State<OhmScreen> {
  static const _bgColor   = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF161B22);

  final _voltageCtrl    = TextEditingController();
  final _currentCtrl    = TextEditingController();
  final _resistanceCtrl = TextEditingController();

  // Resultado principal
  String? _resultLabel;
  String? _resultValue;

  // Resultados derivados
  List<_DerivedResult>? _derived;

  String? _errorMsg;

  @override
  void dispose() {
    _voltageCtrl.dispose();
    _currentCtrl.dispose();
    _resistanceCtrl.dispose();
    super.dispose();
  }

  // ─── Formateo inteligente ─────────────────────────────────────────────────

  String _formatValue(double val, String unit) {
    if (val == 0) return '0 $unit';
    final abs = val.abs();

    String num;
    String prefix;

    if (unit == 'V') {
      if (abs >= 1000)       { num = (val / 1000).toStringAsFixed(4); prefix = 'k'; }
      else if (abs >= 1)     { num = val.toStringAsFixed(4);           prefix = '';  }
      else if (abs >= 1e-3)  { num = (val * 1000).toStringAsFixed(4);  prefix = 'm'; }
      else                   { num = (val * 1e6).toStringAsFixed(4);   prefix = 'µ'; }
      return '${_trim(num)} $prefix$unit';
    }

    if (unit == 'A') {
      if (abs >= 1)          { num = val.toStringAsFixed(4);           prefix = '';  }
      else if (abs >= 1e-3)  { num = (val * 1000).toStringAsFixed(4);  prefix = 'm'; }
      else if (abs >= 1e-6)  { num = (val * 1e6).toStringAsFixed(4);   prefix = 'µ'; }
      else                   { num = (val * 1e9).toStringAsFixed(4);   prefix = 'n'; }
      return '${_trim(num)} $prefix$unit';
    }

    if (unit == 'Ω') {
      if (abs >= 1e6)        { num = (val / 1e6).toStringAsFixed(4);  prefix = 'M'; }
      else if (abs >= 1000)  { num = (val / 1000).toStringAsFixed(4); prefix = 'k'; }
      else                   { num = val.toStringAsFixed(4);           prefix = '';  }
      return '${_trim(num)} $prefix$unit';
    }

    if (unit == 'W') {
      if (abs >= 1000)       { num = (val / 1000).toStringAsFixed(4); prefix = 'k'; }
      else if (abs >= 1)     { num = val.toStringAsFixed(4);           prefix = '';  }
      else if (abs >= 1e-3)  { num = (val * 1000).toStringAsFixed(4); prefix = 'm'; }
      else                   { num = (val * 1e6).toStringAsFixed(4);  prefix = 'µ'; }
      return '${_trim(num)} $prefix$unit';
    }

    return '${val.toStringAsFixed(4)} $unit';
  }

  String _trim(String s) =>
      s.contains('.') ? s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '') : s;

  // ─── Lógica de cálculo ────────────────────────────────────────────────────

  void _calculate() {
    setState(() {
      _errorMsg  = null;
      _resultLabel = null;
      _resultValue = null;
      _derived   = null;
    });

    final v = double.tryParse(_voltageCtrl.text);
    final i = double.tryParse(_currentCtrl.text);
    final r = double.tryParse(_resistanceCtrl.text);

    // Validar que exactamente un campo esté vacío
    final filled = [v, i, r].where((x) => x != null).length;
    if (filled < 2) {
      setState(() => _errorMsg = 'Ingresa dos valores para calcular el tercero.');
      return;
    }
    if (filled == 3) {
      setState(() => _errorMsg = 'Deja un campo vacío — ese será el que se calcule.');
      return;
    }

    // Validar que no sean cero o negativos
    for (final val in [v, i, r]) {
      if (val != null && val <= 0) {
        setState(() => _errorMsg = 'Los valores deben ser mayores a 0.');
        return;
      }
    }

    double calcV = v ?? 0;
    double calcI = i ?? 0;
    double calcR = r ?? 0;

    if (v == null) {
      // Calcular voltaje
      calcV = calcI * calcR;
      setState(() {
        _resultLabel = 'Voltaje';
        _resultValue = _formatValue(calcV, 'V');
        _derived = _getDerived(calcV, calcI, calcR);
      });
    } else if (i == null) {
      // Calcular corriente
      calcI = calcV / calcR;
      setState(() {
        _resultLabel = 'Corriente';
        _resultValue = _formatValue(calcI, 'A');
        _derived = _getDerived(calcV, calcI, calcR);
      });
    } else {
      // Calcular resistencia
      calcR = calcV / calcI;
      setState(() {
        _resultLabel = 'Resistencia';
        _resultValue = _formatValue(calcR, 'Ω');
        _derived = _getDerived(calcV, calcI, calcR);
      });
    }
  }

  List<_DerivedResult> _getDerived(double v, double i, double r) {
    final p = v * i;
    return [
      _DerivedResult('Potencia',    'P = V × I',    _formatValue(p, 'W'),  Icons.flash_on),
      _DerivedResult('Voltaje',     'V = I × R',    _formatValue(v, 'V'),  Icons.electric_bolt),
      _DerivedResult('Corriente',   'I = V / R',    _formatValue(i, 'A'),  Icons.moving),
      _DerivedResult('Resistencia', 'R = V / I',    _formatValue(r, 'Ω'), Icons.memory),
    ];
  }

  void _reset() {
    _voltageCtrl.clear();
    _currentCtrl.clear();
    _resistanceCtrl.clear();
    setState(() {
      _resultLabel = null;
      _resultValue = null;
      _derived     = null;
      _errorMsg    = null;
    });
  }

  // ─── UI helpers ───────────────────────────────────────────────────────────

  Widget _buildField(String label, TextEditingController ctrl, String suffix) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          labelStyle: const TextStyle(color: Colors.white54),
          suffixStyle: const TextStyle(color: Colors.cyanAccent, fontSize: 15),
          filled: true,
          fillColor: _bgColor,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.cyanAccent),
          ),
        ),
      ),
    );
  }

  Widget _buildDerivedCard(_DerivedResult d) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(d.icon, color: Colors.cyanAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.label,
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 11)),
                Text(d.formula,
                    style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        fontFamily: 'monospace')),
              ],
            ),
          ),
          Text(d.value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Ley de Ohm'),
        centerTitle: true,
        backgroundColor: _cardColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white54),
            tooltip: 'Limpiar',
            onPressed: _reset,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Instrucción
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.cyanAccent.withOpacity(0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Colors.cyanAccent, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ingresa dos valores y deja vacío el que quieres calcular.',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Campos
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildField('Voltaje (V)', _voltageCtrl, 'V'),
                  _buildField('Corriente (I)', _currentCtrl, 'A'),
                  _buildField('Resistencia (R)', _resistanceCtrl, 'Ω'),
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

            // Resultado principal
            if (_resultValue != null) ...[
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
                    Text(
                      _resultLabel!,
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _resultValue!,
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Valores derivados
              const SizedBox(height: 16),
              const Text('Valores del circuito',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: _derived!
                      .asMap()
                      .entries
                      .map((e) => Padding(
                            padding: EdgeInsets.only(
                                bottom: e.key < _derived!.length - 1 ? 10 : 0),
                            child: _buildDerivedCard(e.value),
                          ))
                      .toList(),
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

// ─── Modelo ──────────────────────────────────────────────────────────────────

class _DerivedResult {
  final String label;
  final String formula;
  final String value;
  final IconData icon;
  _DerivedResult(this.label, this.formula, this.value, this.icon);
}