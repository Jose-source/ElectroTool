// lib/utils/number_converter.dart

class NumberConverter {
  // ─── CONVERSIÓN DE BASES ──────────────────────────────────────────────────────

  /// Parsea un string en la base dada y devuelve el valor entero (sin signo)
  /// Retorna null si el input es inválido para esa base
  static int? parse(String input, int base) {
    final clean = input.trim().toUpperCase();
    if (clean.isEmpty) return null;
    try {
      return int.parse(clean, radix: base);
    } catch (_) {
      return null;
    }
  }

  /// Convierte un entero a string en la base dada
  static String toBase(int value, int base, {bool uppercase = true}) {
    final s = value.toRadixString(base);
    return uppercase ? s.toUpperCase() : s;
  }

  /// Formatea binario en grupos de 4 bits separados por espacio
  static String formatBinary(int value, {int bits = 0}) {
    String bin = value.toRadixString(2);
    if (bits > 0) bin = bin.padLeft(bits, '0');
    // Agrupar de 4 en 4 desde la derecha
    final buf = StringBuffer();
    final padded = bin.padLeft(((bin.length + 3) ~/ 4) * 4, '0');
    for (int i = 0; i < padded.length; i += 4) {
      if (i > 0) buf.write(' ');
      buf.write(padded.substring(i, i + 4));
    }
    return buf.toString();
  }

  /// Formatea hexadecimal en grupos de 2 con espacios: "FF A3 01"
  static String formatHex(int value, {int bits = 0}) {
    int bytes = bits > 0 ? bits ~/ 8 : 0;
    String hex = value.toRadixString(16).toUpperCase();
    if (bytes > 0) hex = hex.padLeft(bytes * 2, '0');
    // Agrupar de 2 en 2
    final padded = hex.padLeft(((hex.length + 1) ~/ 2) * 2, '0');
    final buf = StringBuffer();
    for (int i = 0; i < padded.length; i += 2) {
      if (i > 0) buf.write(' ');
      buf.write(padded.substring(i, i + 2));
    }
    return buf.toString();
  }

  // ─── COMPLEMENTO ─────────────────────────────────────────────────────────────

  static ComplementResult complement(int value, int bits) {
    final int mask = (1 << bits) - 1;
    final int c1 = (~value) & mask;
    final int c2 = (c1 + 1) & mask;

    // ¿Es negativo en complemento a 2?
    final bool isNegative = (value & (1 << (bits - 1))) != 0;
    final int signedValue = isNegative ? value - (1 << bits) : value;

    return ComplementResult(
      original: value & mask,
      complement1: c1,
      complement2: c2,
      bits: bits,
      isNegative: isNegative,
      signedValue: signedValue,
    );
  }

  // ─── OPERACIONES LÓGICAS ──────────────────────────────────────────────────────

  static LogicResult logicOp(int a, int b, LogicOp op, int bits) {
    final int mask = bits < 64 ? (1 << bits) - 1 : -1;
    int result;
    switch (op) {
      case LogicOp.and:
        result = a & b;
      case LogicOp.or:
        result = a | b;
      case LogicOp.xor:
        result = a ^ b;
      case LogicOp.not:
        result = (~a) & mask;
      case LogicOp.nand:
        result = (~(a & b)) & mask;
      case LogicOp.nor:
        result = (~(a | b)) & mask;
    }
    return LogicResult(value: result & mask, op: op, a: a, b: b, bits: bits);
  }

  // ─── VALIDACIÓN DE DÍGITOS ────────────────────────────────────────────────────

  static bool isValidDigit(String digit, int base) {
    final d = digit.toUpperCase();
    switch (base) {
      case 2:  return '01'.contains(d);
      case 8:  return '01234567'.contains(d);
      case 10: return '0123456789'.contains(d);
      case 16: return '0123456789ABCDEF'.contains(d);
      default: return false;
    }
  }

  // ─── TECLADO: dígitos disponibles por base ────────────────────────────────────
  static const List<String> hexDigits = [
    '7','8','9','A','B',
    '4','5','6','C','D',
    '1','2','3','E','F',
    '0','0','0','DEL','CLR',
  ];

  // Layout del teclado para cada base (activo/inactivo)
  static bool isDigitActive(String digit, int base) {
    if (digit == 'DEL' || digit == 'CLR') return true;
    return isValidDigit(digit, base);
  }

  // ─── NOMBRE DE LA BASE ────────────────────────────────────────────────────────
  static String baseName(int base) {
    switch (base) {
      case 2:  return 'BIN';
      case 8:  return 'OCT';
      case 10: return 'DEC';
      case 16: return 'HEX';
      default: return '$base';
    }
  }

  static String basePrefix(int base) {
    switch (base) {
      case 2:  return '0b';
      case 8:  return '0o';
      case 10: return '';
      case 16: return '0x';
      default: return '';
    }
  }
}

// ─── MODELOS ──────────────────────────────────────────────────────────────────

class ComplementResult {
  final int original;
  final int complement1;
  final int complement2;
  final int bits;
  final bool isNegative;
  final int signedValue;

  const ComplementResult({
    required this.original,
    required this.complement1,
    required this.complement2,
    required this.bits,
    required this.isNegative,
    required this.signedValue,
  });
}

enum LogicOp { and, or, xor, not, nand, nor }

class LogicResult {
  final int value;
  final LogicOp op;
  final int a;
  final int b;
  final int bits;

  const LogicResult({
    required this.value,
    required this.op,
    required this.a,
    required this.b,
    required this.bits,
  });

  String get opSymbol {
    switch (op) {
      case LogicOp.and:  return 'AND';
      case LogicOp.or:   return 'OR';
      case LogicOp.xor:  return 'XOR';
      case LogicOp.not:  return 'NOT A';
      case LogicOp.nand: return 'NAND';
      case LogicOp.nor:  return 'NOR';
    }
  }
}