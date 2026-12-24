import 'package:material_ui/material_ui.dart';

/// Supported unit converter categories.
enum UnitCategory {
  length('Length', Icons.straighten_rounded),
  weight('Weight', Icons.scale_rounded),
  temperature('Temp', Icons.thermostat_rounded),
  digitalStorage('Storage', Icons.sd_storage_rounded);

  const UnitCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Definition of a single unit with conversions to/from the category base unit.
class UnitDefinition {
  const UnitDefinition({
    required this.id,
    required this.name,
    required this.symbol,
    required this.toBase,
    required this.fromBase,
  });

  final String id;
  final String name;
  final String symbol;
  final double Function(double value) toBase;
  final double Function(double baseValue) fromBase;
}

/// Static unit catalog for Length, Weight, Temperature, and Digital Storage.
class UnitCatalog {
  UnitCatalog._();

  static List<UnitDefinition> unitsFor(UnitCategory category) {
    return switch (category) {
      UnitCategory.length => lengthUnits,
      UnitCategory.weight => weightUnits,
      UnitCategory.temperature => temperatureUnits,
      UnitCategory.digitalStorage => storageUnits,
    };
  }

  static UnitDefinition _linear(
    String id,
    String name,
    String symbol,
    double factorToBase,
  ) {
    return UnitDefinition(
      id: id,
      name: name,
      symbol: symbol,
      toBase: (v) => v * factorToBase,
      fromBase: (b) => b / factorToBase,
    );
  }

  // Base unit: meter (m)
  static final List<UnitDefinition> lengthUnits = [
    _linear('mm', 'Millimeter', 'mm', 0.001),
    _linear('cm', 'Centimeter', 'cm', 0.01),
    _linear('m', 'Meter', 'm', 1.0),
    _linear('km', 'Kilometer', 'km', 1000.0),
    _linear('in', 'Inch', 'in', 0.0254),
    _linear('ft', 'Foot', 'ft', 0.3048),
    _linear('yd', 'Yard', 'yd', 0.9144),
    _linear('mi', 'Mile', 'mi', 1609.344),
  ];

  // Base unit: kilogram (kg)
  static final List<UnitDefinition> weightUnits = [
    _linear('mg', 'Milligram', 'mg', 0.000001),
    _linear('g', 'Gram', 'g', 0.001),
    _linear('kg', 'Kilogram', 'kg', 1.0),
    _linear('t', 'Metric Ton', 't', 1000.0),
    _linear('oz', 'Ounce', 'oz', 0.028349523125),
    _linear('lb', 'Pound', 'lb', 0.45359237),
  ];

  // Base unit: Celsius (°C)
  static final List<UnitDefinition> temperatureUnits = [
    UnitDefinition(
      id: 'c',
      name: 'Celsius',
      symbol: '°C',
      toBase: (v) => v,
      fromBase: (b) => b,
    ),
    UnitDefinition(
      id: 'f',
      name: 'Fahrenheit',
      symbol: '°F',
      toBase: (v) => (v - 32.0) * 5.0 / 9.0,
      fromBase: (b) => b * 9.0 / 5.0 + 32.0,
    ),
    UnitDefinition(
      id: 'k',
      name: 'Kelvin',
      symbol: 'K',
      toBase: (v) => v - 273.15,
      fromBase: (b) => b + 273.15,
    ),
  ];

  // Base unit: byte (B), IEC binary multiples (1 KB = 1024 B)
  static final List<UnitDefinition> storageUnits = [
    _linear('b', 'Byte', 'B', 1.0),
    _linear('kb', 'Kilobyte', 'KB', 1024.0),
    _linear('mb', 'Megabyte', 'MB', 1024.0 * 1024.0),
    _linear('gb', 'Gigabyte', 'GB', 1024.0 * 1024.0 * 1024.0),
    _linear('tb', 'Terabyte', 'TB', 1024.0 * 1024.0 * 1024.0 * 1024.0),
    _linear(
      'pb',
      'Petabyte',
      'PB',
      1024.0 * 1024.0 * 1024.0 * 1024.0 * 1024.0,
    ),
  ];
}
