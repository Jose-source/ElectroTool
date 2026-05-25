// Archivo unificado de unidades eléctricas y físicas
// Reemplaza electrical_units.dart, unit_converter.dart y electrical_converter.dart

class ElectricalUnits {
  // ⚡ Voltaje
  static const Map<String, double> voltage = {
    "µV": 1e-6,
    "mV": 1e-3,
    "V":  1,
    "kV": 1e3,
  };

  // 🔌 Corriente
  static const Map<String, double> current = {
    "µA": 1e-6,
    "mA": 1e-3,
    "A":  1,
    "kA": 1e3,
  };

  // 🧲 Resistencia
  static const Map<String, double> resistance = {
    "Ω":  1,
    "kΩ": 1e3,
    "MΩ": 1e6,
  };

  // 🔥 Potencia
  static const Map<String, double> power = {
    "µW": 1e-6,
    "mW": 1e-3,
    "W":  1,
    "kW": 1e3,
    "MW": 1e6,
  };

  // 📡 Frecuencia
  static const Map<String, double> frequency = {
    "Hz":  1,
    "kHz": 1e3,
    "MHz": 1e6,
    "GHz": 1e9,
  };

  // 🔋 Capacitancia
  static const Map<String, double> capacitance = {
    "pF": 1e-12,
    "nF": 1e-9,
    "µF": 1e-6,
    "mF": 1e-3,
    "F":  1,
  };

  // 🌀 Inductancia
  static const Map<String, double> inductance = {
    "µH": 1e-6,
    "mH": 1e-3,
    "H":  1,
  };

  // 📐 Energía
  static const Map<String, double> energy = {
    "µJ": 1e-6,
    "mJ": 1e-3,
    "J":  1,
    "kJ": 1e3,
    "MJ": 1e6,
    "Wh": 3600,
    "kWh": 3.6e6,
  };

  // Mapa global de categorías
  static Map<String, Map<String, double>> get all => {
    "Voltaje":     voltage,
    "Corriente":   current,
    "Resistencia": resistance,
    "Potencia":    power,
    "Frecuencia":  frequency,
    "Capacitancia": capacitance,
    "Inductancia": inductance,
    "Energía":     energy,
  };
}