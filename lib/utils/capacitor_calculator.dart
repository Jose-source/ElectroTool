// lib/utils/capacitor_calculator.dart

import 'dart:math';
import 'dart:ui' show Offset;

class CapacitorCalculator {
  // ─── TOLERANCIAS POR LETRA ────────────────────────────────────────────────────
  static const Map<String, String> toleranceCodes = {
    "B": "±0.1 pF",
    "C": "±0.25 pF",
    "D": "±0.5 pF",
    "F": "±1%",
    "G": "±2%",
    "J": "±5%",
    "K": "±10%",
    "M": "±20%",
    "Z": "-20% / +80%",
  };

  // ─── VOLTAJES NOMINALES COMUNES ───────────────────────────────────────────────
  static const Map<String, String> voltageCodes = {
    "A": "10V",  "B": "12.5V", "C": "16V",  "D": "20V",
    "E": "25V",  "F": "32V",   "G": "40V",  "H": "50V",
    "J": "63V",  "K": "80V",   "L": "100V", "M": "125V",
    "N": "160V", "P": "200V",  "Q": "250V", "R": "315V",
    "S": "400V", "T": "500V",  "U": "630V", "V": "800V",
    "W": "1000V","X": "2000V", "Y": "2500V","Z": "3000V",
  };

  // ─── DECODIFICADOR DE CÓDIGO 3 DÍGITOS ───────────────────────────────────────
  /// Ejemplo: "104" → 100000 pF = 100 nF
  /// Los dos primeros dígitos son significativos, el tercero es el exponente de 10
  static CapacitorCodeResult? decodeCode(String code) {
    final clean = code.trim();
    if (clean.length < 2 || clean.length > 3) return null;

    // Validar que sean dígitos
    if (!RegExp(r'^\d+$').hasMatch(clean)) return null;

    double pF;

    if (clean.length == 2) {
      // Código de 2 dígitos: valor directo en pF
      pF = double.tryParse(clean) ?? 0;
    } else {
      // Código de 3 dígitos
      final int d1 = int.parse(clean[0]);
      final int d2 = int.parse(clean[1]);
      final int exp = int.parse(clean[2]);

      if (exp == 8) {
        // Caso especial: multiplicador 0.01
        pF = (d1 * 10 + d2) * 0.01;
      } else if (exp == 9) {
        // Caso especial: multiplicador 0.1
        pF = (d1 * 10 + d2) * 0.1;
      } else {
        pF = (d1 * 10 + d2) * pow(10, exp).toDouble();
      }
    }

    return CapacitorCodeResult(picofarads: pF);
  }

  /// Encode inverso: dado un valor en pF, devuelve el código de 3 dígitos
  static String? encodeCode(double pF) {
    if (pF <= 0) return null;

    // Buscar el exponente que permita representar el valor
    for (int exp = 0; exp <= 9; exp++) {
      double divisor;
      if (exp == 8) {
        divisor = 0.01;
      } else if (exp == 9) {
        divisor = 0.1;
      } else {
        divisor = pow(10, exp).toDouble();
      }

      final double significand = pF / divisor;
      if (significand >= 10 && significand < 100) {
        final int rounded = significand.round();
        if ((rounded / significand - 1).abs() < 0.01) {
          return "${rounded}$exp";
        }
      }
    }

    // Valores < 10 pF: código de 2 dígitos
    if (pF < 10 && pF == pF.roundToDouble()) {
      return pF.toInt().toString().padLeft(2, '0');
    }

    return null;
  }

  // ─── CONVERSIÓN DE UNIDADES ───────────────────────────────────────────────────
  static const Map<String, double> _unitToPf = {
    "pF": 1,
    "nF": 1e3,
    "µF": 1e6,
    "mF": 1e9,
    "F":  1e12,
  };

  static CapacitorConversionResult convert(double value, String fromUnit) {
    final double pF = value * (_unitToPf[fromUnit] ?? 1);
    return CapacitorConversionResult(
      pF: pF,
      nF: pF / 1e3,
      uF: pF / 1e6,
      mF: pF / 1e9,
      F:  pF / 1e12,
    );
  }

  static double? parseCapacitance(String input) {
    final clean = input.trim().toLowerCase()
        .replaceAll(',', '.')
        .replaceAll(' ', '');

    double scale = 1.0;
    String number = clean;

    // Detectar unidad y escala
    if (clean.endsWith('mf') || clean.endsWith('mF')) {
      scale = 1e9; number = clean.substring(0, clean.length - 2);
    } else if (clean.endsWith('µf') || clean.endsWith('uf') || clean.endsWith('µF')) {
      scale = 1e6; number = clean.substring(0, clean.length - 2);
    } else if (clean.endsWith('nf') || clean.endsWith('nF')) {
      scale = 1e3; number = clean.substring(0, clean.length - 2);
    } else if (clean.endsWith('pf') || clean.endsWith('pF')) {
      scale = 1.0; number = clean.substring(0, clean.length - 2);
    } else if (clean.endsWith('f')) {
      scale = 1e12; number = clean.substring(0, clean.length - 1);
    } else if (clean.endsWith('µ') || clean.endsWith('u')) {
      scale = 1e6; number = clean.substring(0, clean.length - 1);
    } else if (clean.endsWith('n')) {
      scale = 1e3; number = clean.substring(0, clean.length - 1);
    } else if (clean.endsWith('p')) {
      scale = 1.0; number = clean.substring(0, clean.length - 1);
    } else if (clean.endsWith('m')) {
      scale = 1e9; number = clean.substring(0, clean.length - 1);
    }

    final parsed = double.tryParse(number);
    if (parsed == null) return null;
    return parsed * scale; // en pF
  }

  // ─── CIRCUITO RC ─────────────────────────────────────────────────────────────

  /// τ = R × C
  static RCResult calcRC({
    required double ohms,
    required double farads,
    double? vin,
    double? targetTime,
    double? targetVoltage,
  }) {
    final double tau = ohms * farads;
    final double fc = 1 / (2 * pi * tau);
    final double t63 = tau;          // 1τ → 63.2%
    final double t99 = 5 * tau;      // 5τ → 99.3%

    double? vAtTime;
    if (vin != null && targetTime != null) {
      vAtTime = vin * (1 - exp(-targetTime / tau));
    }

    double? timeForV;
    if (vin != null && targetVoltage != null && targetVoltage < vin) {
      timeForV = -tau * log(1 - targetVoltage / vin);
    }

    return RCResult(
      tau: tau,
      fc: fc,
      t63: t63,
      t99: t99,
      vAtTime: vAtTime,
      timeForV: timeForV,
    );
  }

  // ─── CURVA RC: puntos para CustomPainter ─────────────────────────────────────
  /// Devuelve N puntos normalizados (x: 0..1 en 5τ, y: 0..1 en Vin)
  static List<Offset> rcCurvePoints({int steps = 120}) {
    final List<Offset> points = [];
    for (int i = 0; i <= steps; i++) {
      final double t = i / steps; // 0..1 mapeado a 0..5τ
      final double v = 1 - exp(-5 * t); // normalizado
      points.add(Offset(t, v));
    }
    return points;
  }

  // ─── FORMATEADORES ────────────────────────────────────────────────────────────
  static String formatCapacitance(double pF) {
    if (pF <= 0) return "0 pF";
    if (pF >= 1e12) return "${CapacitorCalculator.trimValue(pF / 1e12)} F";
    if (pF >= 1e9)  return "${CapacitorCalculator.trimValue(pF / 1e9)} mF";
    if (pF >= 1e6)  return "${CapacitorCalculator.trimValue(pF / 1e6)} µF";
    if (pF >= 1e3)  return "${CapacitorCalculator.trimValue(pF / 1e3)} nF";
    return "${CapacitorCalculator.trimValue(pF)} pF";
  }

  static String formatTime(double seconds) {
    if (seconds.abs() >= 1)     return "${CapacitorCalculator.trimValue(seconds)} s";
    if (seconds.abs() >= 1e-3)  return "${CapacitorCalculator.trimValue(seconds * 1e3)} ms";
    if (seconds.abs() >= 1e-6)  return "${CapacitorCalculator.trimValue(seconds * 1e6)} µs";
    if (seconds.abs() >= 1e-9)  return "${CapacitorCalculator.trimValue(seconds * 1e9)} ns";
    return "${CapacitorCalculator.trimValue(seconds * 1e12)} ps";
  }

  static String formatFreq(double hz) {
    if (hz >= 1e9) return "${CapacitorCalculator.trimValue(hz / 1e9)} GHz";
    if (hz >= 1e6) return "${CapacitorCalculator.trimValue(hz / 1e6)} MHz";
    if (hz >= 1e3) return "${CapacitorCalculator.trimValue(hz / 1e3)} kHz";
    return "${CapacitorCalculator.trimValue(hz)} Hz";
  }

  static String formatR(double ohms) {
    if (ohms >= 1e6) return "${CapacitorCalculator.trimValue(ohms / 1e6)} MΩ";
    if (ohms >= 1e3) return "${CapacitorCalculator.trimValue(ohms / 1e3)} kΩ";
    return "${CapacitorCalculator.trimValue(ohms)} Ω";
  }

  static String formatV(double v) {
    if (v.abs() >= 1e3) return "${CapacitorCalculator.trimValue(v / 1e3)} kV";
    if (v.abs() >= 1)   return "${CapacitorCalculator.trimValue(v)} V";
    return "${CapacitorCalculator.trimValue(v * 1e3)} mV";
  }

  static String trimValue(double v) {
    if (v != v) return "—";
    if (v.isInfinite) return "∞";
    if (v == v.truncateToDouble()) return v.toInt().toString();
    final s = v.toStringAsFixed(4);
    return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  // Parser de resistencia (reutiliza patrón del proyecto)
  static double? parseResistance(String input) {
    final clean = input.trim().toLowerCase()
        .replaceAll(',', '.')
        .replaceAll('ohm', '')
        .replaceAll('ω', '')
        .replaceAll(' ', '');

    double scale = 1.0;
    String number = clean;

    final kPat = RegExp(r'^(\d+\.?\d*)k(\d*)$');
    final mPat = RegExp(r'^(\d+\.?\d*)m(\d*)$');
    final km = kPat.firstMatch(clean);
    final mm = mPat.firstMatch(clean);

    if (km != null) {
      return double.tryParse('${km.group(1)!}.${km.group(2)!.isEmpty ? '0' : km.group(2)!}')! * 1e3;
    }
    if (mm != null) {
      return double.tryParse('${mm.group(1)!}.${mm.group(2)!.isEmpty ? '0' : mm.group(2)!}')! * 1e6;
    }

    if (clean.endsWith('k')) { scale = 1e3; number = clean.substring(0, clean.length - 1); }
    else if (clean.endsWith('m')) { scale = 1e6; number = clean.substring(0, clean.length - 1); }
    else if (clean.endsWith('g')) { scale = 1e9; number = clean.substring(0, clean.length - 1); }

    final parsed = double.tryParse(number);
    if (parsed == null) return null;
    return parsed * scale;
  }

  // Parser de tiempo
  static double? parseTime(String input) {
    final clean = input.trim().toLowerCase().replaceAll(',', '.').replaceAll(' ', '');
    double scale = 1.0;
    String number = clean;

    if (clean.endsWith('ms')) { scale = 1e-3; number = clean.substring(0, clean.length - 2); }
    else if (clean.endsWith('µs') || clean.endsWith('us')) { scale = 1e-6; number = clean.substring(0, clean.length - 2); }
    else if (clean.endsWith('ns')) { scale = 1e-9; number = clean.substring(0, clean.length - 2); }
    else if (clean.endsWith('ps')) { scale = 1e-12; number = clean.substring(0, clean.length - 2); }
    else if (clean.endsWith('s')) { scale = 1.0; number = clean.substring(0, clean.length - 1); }

    final parsed = double.tryParse(number);
    if (parsed == null) return null;
    return parsed * scale;
  }
}

// ─── MODELOS ──────────────────────────────────────────────────────────────────

class CapacitorCodeResult {
  final double picofarads;
  const CapacitorCodeResult({required this.picofarads});

  double get nanofarads  => picofarads / 1e3;
  double get microfarads => picofarads / 1e6;
  double get millifarads => picofarads / 1e9;
  double get farads      => picofarads / 1e12;
}

class CapacitorConversionResult {
  final double pF, nF, uF, mF, F;
  const CapacitorConversionResult({
    required this.pF,
    required this.nF,
    required this.uF,
    required this.mF,
    required this.F,
  });
}

class RCResult {
  final double tau;   // segundos
  final double fc;    // Hz
  final double t63;   // segundos a 63.2%
  final double t99;   // segundos a 99.3%
  final double? vAtTime;
  final double? timeForV;

  const RCResult({
    required this.tau,
    required this.fc,
    required this.t63,
    required this.t99,
    this.vAtTime,
    this.timeForV,
  });
}