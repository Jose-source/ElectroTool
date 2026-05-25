import 'package:flutter/material.dart';
import '../utils/electrical_units.dart';
import '../utils/electrical_converter.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  static const _bgColor  = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF161B22);

  final _inputController = TextEditingController();

  String _category = "Voltaje";
  String _fromUnit = "V";
  String _toUnit   = "mV";
  double _result   = 0;
  bool   _hasResult = false;

  final Map<String, Map<String, double>> _categories = ElectricalUnits.all;

  // Iconos por categoría
  final Map<String, IconData> _categoryIcons = {
    "Voltaje":      Icons.electric_bolt,
    "Corriente":    Icons.moving,
    "Resistencia":  Icons.memory,
    "Potencia":     Icons.flash_on,
    "Frecuencia":   Icons.waves,
    "Capacitancia": Icons.battery_charging_full,
    "Inductancia":  Icons.loop,
    "Energía":      Icons.bolt,
  };

  List<String> get _units => _categories[_category]!.keys.toList();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final value = double.tryParse(_inputController.text);
    if (value == null) {
      setState(() => _hasResult = false);
      return;
    }
    setState(() {
      _result = ElectricalConverter.convert(
        value: value,
        type: _categories[_category]!,
        from: _fromUnit,
        to: _toUnit,
      );
      _hasResult = true;
    });
  }

  void _swap() {
    setState(() {
      final tmp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = tmp;
      if (_hasResult) _convert();
    });
  }

  void _onCategoryChanged(String newCategory) {
    setState(() {
      _category = newCategory;
      _fromUnit = _categories[_category]!.keys.first;
      _toUnit   = _categories[_category]!.keys.last;
      _hasResult = false;
      _inputController.clear();
    });
  }

  // ─── Widgets ───────────────────────────────────────────────────────────────

  Widget _buildCategorySelector() {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _categories.keys.map((cat) {
          final selected = _category == cat;
          return GestureDetector(
            onTap: () => _onCategoryChanged(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.cyanAccent.withOpacity(0.15)
                    : _cardColor,
                border: Border.all(
                  color: selected ? Colors.cyanAccent : Colors.white24,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _categoryIcons[cat] ?? Icons.calculate,
                    color: selected ? Colors.cyanAccent : Colors.white38,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat,
                    style: TextStyle(
                      color: selected ? Colors.cyanAccent : Colors.white54,
                      fontSize: 13,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUnitDropdown(String label, String value,
      ValueChanged<String?> onChanged) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: const Color(0xFF1C2333),
            style: const TextStyle(color: Colors.white, fontSize: 15),
            icon: const Icon(Icons.expand_more, color: Colors.cyanAccent, size: 20),
            hint: Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
            items: _units.map((u) {
              return DropdownMenuItem(
                value: u,
                child: Text(u,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
              );
            }).toList(),
            onChanged: (v) {
              onChanged(v);
              if (_hasResult || _inputController.text.isNotEmpty) _convert();
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Conversor'),
        centerTitle: true,
        backgroundColor: _cardColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Selector de categoría (chips horizontales)
            _buildCategorySelector(),
            const SizedBox(height: 18),

            // Card principal
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Input
                  const Text('Valor a convertir',
                      style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _inputController,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18),
                    onChanged: (_) => _convert(),
                    decoration: InputDecoration(
                      hintText: 'ej. 3.3',
                      hintStyle: const TextStyle(color: Colors.white24),
                      suffixText: _fromUnit,
                      suffixStyle: const TextStyle(
                          color: Colors.cyanAccent, fontSize: 16),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.cyanAccent),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // De / Swap / A
                  Row(
                    children: [
                      _buildUnitDropdown('De', _fromUnit, (v) {
                        setState(() => _fromUnit = v!);
                      }),

                      // Swap button
                      GestureDetector(
                        onTap: _swap,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.cyanAccent.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.cyanAccent.withOpacity(0.4)),
                          ),
                          child: const Icon(Icons.swap_horiz,
                              color: Colors.cyanAccent, size: 20),
                        ),
                      ),

                      _buildUnitDropdown('A', _toUnit, (v) {
                        setState(() => _toUnit = v!);
                      }),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Botón convertir
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _convert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cardColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Convertir',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Resultado
            if (_hasResult) ...[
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
                    Icon(
                      _categoryIcons[_category] ?? Icons.calculate,
                      color: Colors.cyanAccent,
                      size: 28,
                    ),
                    const SizedBox(height: 12),
                    // Valor original
                    Text(
                      '${_inputController.text} $_fromUnit',
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    const Icon(Icons.arrow_downward,
                        color: Colors.white24, size: 16),
                    const SizedBox(height: 4),
                    // Resultado principal
                    Text(
                      '$_result $_toUnit',
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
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