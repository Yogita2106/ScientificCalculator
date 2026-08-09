import 'dart:math' as math;

class UnitCategory {
  final String icon;
  final Map<String, double> units; // value in base unit
  final String? formula;
  final double Function(double, String, String)? customConvert;

  UnitCategory({
    required this.icon,
    required this.units,
    this.formula,
    this.customConvert,
  });

  double convert(double value, String from, String to) {
    if (customConvert != null) {
      return customConvert!(value, from, to);
    }
    final fromFactor = units[from]!;
    final toFactor = units[to]!;
    return value * fromFactor / toFactor;
  }
}

class ConverterData {
  static final Map<String, UnitCategory> categories = {
    'Length': UnitCategory(
      icon: '📏',
      units: {
        'Meter (m)': 1.0,
        'Kilometer (km)': 1000.0,
        'Centimeter (cm)': 0.01,
        'Millimeter (mm)': 0.001,
        'Inch (in)': 0.0254,
        'Foot (ft)': 0.3048,
        'Yard (yd)': 0.9144,
        'Mile (mi)': 1609.344,
        'Nautical Mile': 1852.0,
        'Light Year': 9.461e15,
      },
    ),
    'Area': UnitCategory(
      icon: '⬛',
      formula: '1 m² = 10,000 cm² = 10.764 ft²',
      units: {
        'Sq. Meter (m²)': 1.0,
        'Sq. Kilometer (km²)': 1e6,
        'Sq. Centimeter (cm²)': 1e-4,
        'Sq. Foot (ft²)': 0.092903,
        'Sq. Inch (in²)': 0.00064516,
        'Sq. Yard (yd²)': 0.836127,
        'Sq. Mile (mi²)': 2.59e6,
        'Hectare (ha)': 10000.0,
        'Acre': 4046.86,
      },
    ),
    'Volume': UnitCategory(
      icon: '🧊',
      units: {
        'Liter (L)': 1.0,
        'Milliliter (mL)': 0.001,
        'Cubic Meter (m³)': 1000.0,
        'Cubic Centimeter (cc)': 0.001,
        'Cubic Inch (in³)': 0.0163871,
        'Cubic Foot (ft³)': 28.3168,
        'Gallon (US)': 3.78541,
        'Gallon (UK)': 4.54609,
        'Pint (US)': 0.473176,
        'Cup (US)': 0.236588,
        'Tablespoon': 0.0147868,
        'Teaspoon': 0.00492892,
      },
    ),
    'Weight': UnitCategory(
      icon: '⚖️',
      units: {
        'Kilogram (kg)': 1.0,
        'Gram (g)': 0.001,
        'Milligram (mg)': 1e-6,
        'Pound (lb)': 0.453592,
        'Ounce (oz)': 0.0283495,
        'Ton (metric)': 1000.0,
        'Ton (US)': 907.185,
        'Stone': 6.35029,
        'Carat': 0.0002,
      },
    ),
    'Temperature': UnitCategory(
      icon: '🌡️',
      formula: '°C = (°F - 32) × 5/9 | K = °C + 273.15',
      units: {
        'Celsius (°C)': 1.0,
        'Fahrenheit (°F)': 1.0,
        'Kelvin (K)': 1.0,
        'Rankine (°R)': 1.0,
      },
      customConvert: (value, from, to) {
        // Convert to Celsius first
        double celsius;
        switch (from) {
          case 'Celsius (°C)':
            celsius = value;
            break;
          case 'Fahrenheit (°F)':
            celsius = (value - 32) * 5 / 9;
            break;
          case 'Kelvin (K)':
            celsius = value - 273.15;
            break;
          case 'Rankine (°R)':
            celsius = (value - 491.67) * 5 / 9;
            break;
          default:
            celsius = value;
        }
        // Convert Celsius to target
        switch (to) {
          case 'Celsius (°C)':
            return celsius;
          case 'Fahrenheit (°F)':
            return celsius * 9 / 5 + 32;
          case 'Kelvin (K)':
            return celsius + 273.15;
          case 'Rankine (°R)':
            return (celsius + 273.15) * 9 / 5;
          default:
            return celsius;
        }
      },
    ),
    'Angle': UnitCategory(
      icon: '📐',
      formula: '1 rad = 180°/π ≈ 57.2958° | 1 turn = 360°',
      units: {
        'Degree (°)': 1.0,
        'Radian (rad)': 180 / math.pi,
        'Gradian (grad)': 0.9,
        'Turn': 360.0,
        'Arcminute (′)': 1 / 60,
        'Arcsecond (″)': 1 / 3600,
      },
    ),
    'Speed': UnitCategory(
      icon: '🚀',
      units: {
        'm/s': 1.0,
        'km/h': 1 / 3.6,
        'mph': 0.44704,
        'knot': 0.514444,
        'ft/s': 0.3048,
        'Mach (air)': 340.29,
        'km/s': 1000.0,
      },
    ),
    'Time': UnitCategory(
      icon: '⏱️',
      units: {
        'Second (s)': 1.0,
        'Millisecond (ms)': 0.001,
        'Minute (min)': 60.0,
        'Hour (hr)': 3600.0,
        'Day': 86400.0,
        'Week': 604800.0,
        'Month (avg)': 2629800.0,
        'Year': 31557600.0,
      },
    ),
    'Data': UnitCategory(
      icon: '💾',
      units: {
        'Byte (B)': 1.0,
        'Kilobyte (KB)': 1024.0,
        'Megabyte (MB)': 1048576.0,
        'Gigabyte (GB)': 1073741824.0,
        'Terabyte (TB)': 1.0995e12,
        'Bit': 0.125,
        'Kilobit (Kb)': 128.0,
        'Megabit (Mb)': 131072.0,
        'Gigabit (Gb)': 134217728.0,
      },
    ),
    'Pressure': UnitCategory(
      icon: '🔧',
      formula: '1 atm = 101325 Pa = 760 mmHg',
      units: {
        'Pascal (Pa)': 1.0,
        'Kilopascal (kPa)': 1000.0,
        'Bar': 100000.0,
        'Atmosphere (atm)': 101325.0,
        'PSI': 6894.76,
        'mmHg (Torr)': 133.322,
        'cmH₂O': 98.0665,
        'Megapascal (MPa)': 1e6,
      },
    ),
  };
}