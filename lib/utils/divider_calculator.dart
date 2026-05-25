// lib/utils/divider_calculator.dart

class DividerCalculator {
  // ─── SERIE E24 ───────────────────────────────────────────────────────────────
  static const List<double> _e24Base = [
    1.0, 1.1, 1.2, 1.3, 1.5, 1.6, 1.8, 2.0, 2.2, 2.4, 2.7, 3.0,
    3.3, 3.6, 3.9, 4.3, 4.7, 5.1, 5.6, 6.2, 6.8, 7.5, 8.2, 9.1,
  ];

  /// Devuelve todos los valores E24 desde 1Ω hasta 10MΩ
  static List<double> get e24Values {
    final List<double> values = [];
    for (int decade = 0; decade <= 6; decade++) {
      final double mult = _pow10(decade);
      for (final base in _e24Base) {
        values.add(base * mult);
      }
    }
    return values;
  }

  /// Valor E24 más cercano a [ohms] y error porcentual
  static E24Result nearestE24(double ohms) {
    if (ohms <= 0) return E24Result(value: 0, error: 0);
    final values = e24Values;
    double best = values.first;
    double bestDiff = (best - ohms).abs();
    for (final v in values) {
      final diff = (v - ohms).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = v;
      }
    }
    final error = ((best - ohms) / ohms) * 100;
    return E24Result(value: best, error: error);
  }

  // ─── FORMATEADORES ────────────────────────────────────────────────────────────
  static String formatR(double ohms) {
    if (ohms <= 0) return "0 Ω";
    if (ohms >= 1e6) return "${_trim(ohms / 1e6)} MΩ";
    if (ohms >= 1e3) return "${_trim(ohms / 1e3)} kΩ";
    return "${_trim(ohms)} Ω";
  }

  static String formatV(double volts) {
    if (volts.abs() >= 1000) return "${_trim(volts / 1000)} kV";
    if (volts.abs() >= 1) return "${_trim(volts)} V";
    return "${_trim(volts * 1000)} mV";
  }

  static String formatI(double amps) {
    if (amps.abs() >= 1) return "${_trim(amps)} A";
    if (amps.abs() >= 1e-3) return "${_trim(amps * 1e3)} mA";
    return "${_trim(amps * 1e6)} µA";
  }

  static String formatP(double watts) {
    if (watts >= 1) return "${_trim(watts)} W";
    if (watts >= 1e-3) return "${_trim(watts * 1e3)} mW";
    return "${_trim(watts * 1e6)} µW";
  }

  static String _trim(double v) {
    if (v == v.truncateToDouble()) return v.toInt().toString();
    final s = v.toStringAsFixed(4);
    return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  static double _pow10(int n) {
    double r = 1;
    for (int i = 0; i < n; i++) r *= 10;
    return r;
  }

  // ─── PARSER DE ENTRADA ────────────────────────────────────────────────────────
  /// Acepta "4.7k", "10K", "2.2M", "330", "1.5m" (mili), etc.
  static double? parseValue(String input, {bool isCurrent = false}) {
    final clean = input.trim().toLowerCase().replaceAll(',', '.');

    // Eliminar sufijos de unidad
    String s = clean
        .replaceAll('ohm', '')
        .replaceAll('ω', '')
        .replaceAll(' ', '');

    if (isCurrent) {
      s = s.replaceAll('a', '').replaceAll('amp', '');
    } else {
      s = s.replaceAll('v', '').replaceAll('volt', '');
    }

    // Detectar sufijo de escala
    double scale = 1.0;
    String number = s;

    if (s.endsWith('g')) { scale = 1e9;  number = s.substring(0, s.length - 1); }
    else if (s.endsWith('meg') || s.endsWith('m') && !isCurrent) {
      // 'm' en resistencias = mega; en corriente = mili
      if (s.endsWith('meg')) { scale = 1e6; number = s.substring(0, s.length - 3); }
      else { scale = isCurrent ? 1e-3 : 1e6; number = s.substring(0, s.length - 1); }
    }
    else if (s.endsWith('k')) { scale = 1e3;  number = s.substring(0, s.length - 1); }
    else if (s.endsWith('u') || s.endsWith('µ')) { scale = 1e-6; number = s.substring(0, s.length - 1); }
    else if (s.endsWith('n')) { scale = 1e-9; number = s.substring(0, s.length - 1); }

    // Notación "4k7" → 4700
    final kPat = RegExp(r'^(\d+)k(\d*)$');
    final mPat = RegExp(r'^(\d+)m(\d*)$');
    final km = kPat.firstMatch(s);
    final mm = mPat.firstMatch(s);
    if (km != null) {
      final w = int.tryParse(km.group(1)!) ?? 0;
      final f = km.group(2)!.isEmpty ? '0' : km.group(2)!;
      return double.tryParse('$w.$f')! * 1e3;
    }
    if (mm != null && !isCurrent) {
      final w = int.tryParse(mm.group(1)!) ?? 0;
      final f = mm.group(2)!.isEmpty ? '0' : mm.group(2)!;
      return double.tryParse('$w.$f')! * 1e6;
    }

    final parsed = double.tryParse(number);
    if (parsed == null) return null;
    return parsed * scale;
  }

  // ─── DIVISOR DE TENSIÓN ───────────────────────────────────────────────────────

  /// Vout = Vin × R2 / (R1 + R2)
  /// Con carga: R2_eff = R2‖RL
  static VoltageDividerResult calcVout({
    required double vin,
    required double r1,
    required double r2,
    double? rl,
  }) {
    final double r2eff = rl != null ? _parallel(r2, rl) : r2;
    final double vout = vin * r2eff / (r1 + r2eff);
    final double current = vin / (r1 + r2eff);
    final double pr1 = current * current * r1;
    final double pr2 = current * current * r2eff;
    final double voutIdeal = rl != null ? vin * r2 / (r1 + r2) : vout;
    final double loadError = rl != null
        ? ((voutIdeal - vout) / voutIdeal * 100).abs()
        : 0;

    return VoltageDividerResult(
      vout: vout,
      voutIdeal: voutIdeal,
      current: current,
      pr1: pr1,
      pr2: pr2,
      loadError: loadError,
      r2eff: r2eff,
    );
  }

  /// Dado Vin, Vout deseado y R1, calcula R2
  static double calcR2fromVout({
    required double vin,
    required double vout,
    required double r1,
  }) {
    if (vin == vout) return double.infinity;
    return r1 * vout / (vin - vout);
  }

  /// Dado Vin, Vout deseado y R2, calcula R1
  static double calcR1fromVout({
    required double vin,
    required double vout,
    required double r2,
  }) {
    if (vout == 0) return double.infinity;
    return r2 * (vin - vout) / vout;
  }

  // ─── DIVISOR DE CORRIENTE ─────────────────────────────────────────────────────

  /// I1 = Itotal × R2 / (R1 + R2)
  /// I2 = Itotal × R1 / (R1 + R2)
  static CurrentDividerResult calcCurrentSplit({
    required double itotal,
    required double r1,
    required double r2,
  }) {
    final double total = r1 + r2;
    final double i1 = itotal * r2 / total;
    final double i2 = itotal * r1 / total;
    final double voltage = i1 * r1; // = i2 * r2
    final double pr1 = i1 * i1 * r1;
    final double pr2 = i2 * i2 * r2;
    return CurrentDividerResult(
      i1: i1,
      i2: i2,
      voltage: voltage,
      pr1: pr1,
      pr2: pr2,
    );
  }

  /// Dado Itotal, I1 deseada y R2, calcula R1
  static double calcR1forCurrent({
    required double itotal,
    required double i1,
    required double r2,
  }) {
    if (i1 <= 0 || i1 >= itotal) return double.infinity;
    final double i2 = itotal - i1;
    return r2 * i2 / i1;
  }

  /// Dado Itotal, I2 deseada y R1, calcula R2
  static double calcR2forCurrent({
    required double itotal,
    required double i2,
    required double r1,
  }) {
    if (i2 <= 0 || i2 >= itotal) return double.infinity;
    final double i1 = itotal - i2;
    return r1 * i1 / i2;
  }

  // ─── UTILIDADES ───────────────────────────────────────────────────────────────
  static double _parallel(double a, double b) => (a * b) / (a + b);
}

// ─── MODELOS DE RESULTADO ─────────────────────────────────────────────────────

class VoltageDividerResult {
  final double vout;
  final double voutIdeal;
  final double current;
  final double pr1;
  final double pr2;
  final double loadError; // porcentaje
  final double r2eff;

  const VoltageDividerResult({
    required this.vout,
    required this.voutIdeal,
    required this.current,
    required this.pr1,
    required this.pr2,
    required this.loadError,
    required this.r2eff,
  });
}

class CurrentDividerResult {
  final double i1;
  final double i2;
  final double voltage;
  final double pr1;
  final double pr2;

  const CurrentDividerResult({
    required this.i1,
    required this.i2,
    required this.voltage,
    required this.pr1,
    required this.pr2,
  });
}

class E24Result {
  final double value;
  final double error; // porcentaje, puede ser negativo

  const E24Result({required this.value, required this.error});
}