/// Available peristaltic dosing pumps.
enum DosingPumpType { phUp, phDown, nutrientA, nutrientB }

extension DosingPumpTypeX on DosingPumpType {
  String get label {
    switch (this) {
      case DosingPumpType.phUp:
        return 'pH Up';
      case DosingPumpType.phDown:
        return 'pH Down';
      case DosingPumpType.nutrientA:
        return 'Nutrient A';
      case DosingPumpType.nutrientB:
        return 'Nutrient B';
    }
  }

  String get apiKey {
    switch (this) {
      case DosingPumpType.phUp:
        return 'ph_up';
      case DosingPumpType.phDown:
        return 'ph_down';
      case DosingPumpType.nutrientA:
        return 'nutrient_a';
      case DosingPumpType.nutrientB:
        return 'nutrient_b';
    }
  }

  String get helperDescription {
    switch (this) {
      case DosingPumpType.phUp:
        return 'Gently raises water pH when too acidic';
      case DosingPumpType.phDown:
        return 'Lowers water pH into the optimal nutrient uptake zone';
      case DosingPumpType.nutrientA:
        return 'Adds Nitrogen & Calcium base macro-nutrients';
      case DosingPumpType.nutrientB:
        return 'Adds Phosphorus, Potassium & Magnesium blend';
    }
  }
}

/// Recent pump actuation event logged by ControlsProvider.
class DosingLogEntry {
  final DosingPumpType pump;
  final double volumeMl;
  final DateTime timestamp;
  final String source;

  const DosingLogEntry({
    required this.pump,
    required this.volumeMl,
    required this.timestamp,
    required this.source,
  });
}
