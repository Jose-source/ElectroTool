// Conversor unificado — reemplaza electrical_converter.dart y unit_converter.dart

class ElectricalConverter {
  /// Convierte [value] de la unidad [from] a [to] dentro del mismo [type].
  /// Las unidades deben estar en el mismo mapa (misma magnitud física).
  static double convert({
    required double value,
    required Map<String, double> type,
    required String from,
    required String to,
  }) {
    final base = value * type[from]!;   // → unidad base (SI)
    return base / type[to]!;            // → unidad destino
  }

  /// Formatea el resultado con el número correcto de decimales
  /// y evita notación científica para valores comunes.
  static String format(double value, String unit) {
    if (value == 0) return '0 $unit';

    final abs = value.abs();

    String formatted;
    if (abs >= 1e9) {
      formatted = '${(value / 1e9).toStringAsFixed(4)} G$unit';
    } else if (abs >= 1e6) {
      formatted = '${(value / 1e6).toStringAsFixed(4)} M$unit';
    } else if (abs >= 1e3) {
      formatted = '${(value / 1e3).toStringAsFixed(4)} k$unit';
    } else if (abs >= 1) {
      formatted = '${value.toStringAsFixed(6)} $unit';
    } else if (abs >= 1e-3) {
      formatted = '${(value * 1e3).toStringAsFixed(4)} m$unit';
    } else if (abs >= 1e-6) {
      formatted = '${(value * 1e6).toStringAsFixed(4)} µ$unit';
    } else if (abs >= 1e-9) {
      formatted = '${(value * 1e9).toStringAsFixed(4)} n$unit';
    } else {
      formatted = '${(value * 1e12).toStringAsFixed(4)} p$unit';
    }

    // Limpia ceros finales: "1.500000" → "1.5"
    return _trimZeros(formatted);
  }

  static String _trimZeros(String s) {
    // Solo aplica si hay punto decimal antes de la unidad
    final match = RegExp(r'^([\d.]+)(.*)$').firstMatch(s);
    if (match == null) return s;
    final num = match.group(1)!;
    final rest = match.group(2)!;
    if (!num.contains('.')) return s;
    final trimmed = num.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return '$trimmed$rest';
  }
}