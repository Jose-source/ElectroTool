// lib/utils/resistor_calculator.dart

class ResistorCalculator {
  // ─── DÍGITOS (bandas 1, 2 y en modo 5 bandas también banda 3) ───────────────
  static const Map<String, int> digits = {
    "Negro": 0,
    "Marrón": 1,
    "Rojo": 2,
    "Naranja": 3,
    "Amarillo": 4,
    "Verde": 5,
    "Azul": 6,
    "Violeta": 7,
    "Gris": 8,
    "Blanco": 9,
  };

  // ─── MULTIPLICADORES ─────────────────────────────────────────────────────────
  // Dorado = ×0.1 → 0.1 Ω por dígito; Plateado = ×0.01
  static const Map<String, double> multipliers = {
    "Negro": 1,
    "Marrón": 10,
    "Rojo": 100,
    "Naranja": 1000,
    "Amarillo": 10000,
    "Verde": 100000,
    "Azul": 1000000,
    "Violeta": 10000000,
    "Gris": 100000000,
    "Blanco": 1000000000,
    "Dorado": 0.1,
    "Plateado": 0.01,
  };

  // ─── TOLERANCIA ──────────────────────────────────────────────────────────────
  static const Map<String, String> tolerance = {
    "Marrón": "±1%",
    "Rojo": "±2%",
    "Verde": "±0.5%",
    "Azul": "±0.25%",
    "Violeta": "±0.1%",
    "Gris": "±0.05%",
    "Dorado": "±5%",
    "Plateado": "±10%",
    "Sin banda": "±20%",
  };

  // ─── COLORES HEX (para referencia visual) ────────────────────────────────────
  static const Map<String, int> colorHex = {
    "Negro": 0xFF000000,
    "Marrón": 0xFF795548,
    "Rojo": 0xFFF44336,
    "Naranja": 0xFFFF9800,
    "Amarillo": 0xFFFFEB3B,
    "Verde": 0xFF4CAF50,
    "Azul": 0xFF2196F3,
    "Violeta": 0xFF9C27B0,
    "Gris": 0xFF9E9E9E,
    "Blanco": 0xFFFFFFFF,
    "Dorado": 0xFFFFD700,
    "Plateado": 0xFFB0BEC5,
    "Sin banda": 0x00000000,
  };

  // ─── CÁLCULO DIRECTO (4 bandas) ───────────────────────────────────────────────
  static String calculate({
    required String band1,
    required String band2,
    required String band3, // multiplicador en modo 4 bandas
    required String band4, // tolerancia
  }) {
    final int d1 = digits[band1] ?? 0;
    final int d2 = digits[band2] ?? 0;
    final double mult = multipliers[band3] ?? 1;
    final String tol = tolerance[band4] ?? "";

    final double value = ((d1 * 10) + d2) * mult;
    return "${_format(value)} $tol";
  }

  // ─── CÁLCULO DIRECTO (5 bandas) ───────────────────────────────────────────────
  static String calculate5({
    required String band1,
    required String band2,
    required String band3, // tercer dígito
    required String band4, // multiplicador
    required String band5, // tolerancia
  }) {
    final int d1 = digits[band1] ?? 0;
    final int d2 = digits[band2] ?? 0;
    final int d3 = digits[band3] ?? 0;
    final double mult = multipliers[band4] ?? 1;
    final String tol = tolerance[band5] ?? "";

    final double value = ((d1 * 100) + (d2 * 10) + d3) * mult;
    return "${_format(value)} $tol";
  }

  // ─── BÚSQUEDA INVERSA (4 bandas) ─────────────────────────────────────────────
  /// Dado un valor en Ohms, devuelve la combinación de bandas más cercana.
  /// Retorna null si no se encuentra ninguna combinación válida.
  static Map<String, String>? reverseLookup4(double targetOhms) {
    String? best1, best2, best3, best4;
    double bestError = double.infinity;

    for (final e1 in digits.entries) {
      for (final e2 in digits.entries) {
        for (final em in multipliers.entries) {
          final double value = ((e1.value * 10) + e2.value) * em.value;
          final double error = (value - targetOhms).abs();
          if (error < bestError) {
            bestError = error;
            best1 = e1.key;
            best2 = e2.key;
            best3 = em.key;
          }
        }
      }
    }

    if (best1 == null) return null;

    // Tolerancia por defecto: Dorado (±5%)
    best4 = "Dorado";

    return {
      "band1": best1,
      "band2": best2!,
      "band3": best3!,
      "band4": best4,
    };
  }

  // ─── BÚSQUEDA INVERSA (5 bandas) ─────────────────────────────────────────────
  static Map<String, String>? reverseLookup5(double targetOhms) {
    String? best1, best2, best3, best4, best5;
    double bestError = double.infinity;

    for (final e1 in digits.entries) {
      for (final e2 in digits.entries) {
        for (final e3 in digits.entries) {
          for (final em in multipliers.entries) {
            final double value =
                ((e1.value * 100) + (e2.value * 10) + e3.value) * em.value;
            final double error = (value - targetOhms).abs();
            if (error < bestError) {
              bestError = error;
              best1 = e1.key;
              best2 = e2.key;
              best3 = e3.key;
              best4 = em.key;
            }
          }
        }
      }
    }

    if (best1 == null) return null;

    best5 = "Marrón"; // ±1% por defecto en modo 5 bandas

    return {
      "band1": best1,
      "band2": best2!,
      "band3": best3!,
      "band4": best4!,
      "band5": best5,
    };
  }

  // ─── PARSEO DE ENTRADA DEL USUARIO ───────────────────────────────────────────
  /// Acepta cadenas como "4.7k", "10K", "2.2M", "330", "470ohm", etc.
  static double? parseInput(String input) {
    final clean = input.trim().toLowerCase().replaceAll(',', '.');

    // Eliminar sufijos de unidad comunes al final
    final withoutUnit = clean
        .replaceAll('ohm', '')
        .replaceAll('ω', '')
        .replaceAll('r', '');

    // Detectar sufijo de escala
    double multiplier = 1.0;
    String number = withoutUnit;

    if (withoutUnit.endsWith('m')) {
      multiplier = 1000000;
      number = withoutUnit.substring(0, withoutUnit.length - 1);
    } else if (withoutUnit.endsWith('k')) {
      multiplier = 1000;
      number = withoutUnit.substring(0, withoutUnit.length - 1);
    }

    // Soporte para notación "4k7" → 4700, "2m2" → 2200000
    final kPattern = RegExp(r'^(\d+)k(\d*)$');
    final mPattern = RegExp(r'^(\d+)m(\d*)$');

    final km = kPattern.firstMatch(withoutUnit);
    final mm = mPattern.firstMatch(withoutUnit);

    if (km != null) {
      final whole = int.tryParse(km.group(1)!) ?? 0;
      final frac = km.group(2)!.isEmpty ? '0' : km.group(2)!;
      return double.tryParse('$whole.$frac')! * 1000;
    }

    if (mm != null) {
      final whole = int.tryParse(mm.group(1)!) ?? 0;
      final frac = mm.group(2)!.isEmpty ? '0' : mm.group(2)!;
      return double.tryParse('$whole.$frac')! * 1000000;
    }

    final parsed = double.tryParse(number);
    if (parsed == null) return null;
    return parsed * multiplier;
  }

  // ─── FORMATEADOR INTELIGENTE ──────────────────────────────────────────────────
  static String _format(double value) {
    if (value == 0) return "0 Ω";

    if (value >= 1000000000) {
      return "${_trim(value / 1000000000)} GΩ";
    } else if (value >= 1000000) {
      return "${_trim(value / 1000000)} MΩ";
    } else if (value >= 1000) {
      return "${_trim(value / 1000)} kΩ";
    } else if (value >= 1) {
      return "${_trim(value)} Ω";
    } else {
      // Para valores submiliohmicos (Dorado/Plateado)
      return "${_trim(value * 1000)} mΩ";
    }
  }

  static String _trim(double v) {
    if (v == v.truncateToDouble()) return v.toInt().toString();
    final s = v.toStringAsFixed(3);
    // Eliminar ceros finales innecesarios: "4.700" → "4.7"
    return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  // ─── UTILIDADES PÚBLICAS ──────────────────────────────────────────────────────
  static String formatValue(double ohms) => _format(ohms);
}