enum MetricType {
  uricAcid,
  glucose,
  hemoglobin,
  lipids,
  bloodPressure,
  bmi;

  String get storageValue => name;

  static MetricType fromStorage(String value) {
    return MetricType.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'metricType'),
    );
  }
}

enum GlucoseSubtype {
  fasting,
  random,
  twoHourPostMeal;

  String get storageValue => name;

  static GlucoseSubtype fromStorage(String value) {
    return GlucoseSubtype.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'glucoseSubtype'),
    );
  }
}

enum LipidAnalyte {
  total,
  ldl,
  hdl,
  triglycerides;

  String get storageValue => name;

  static LipidAnalyte fromStorage(String value) {
    return LipidAnalyte.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'lipidAnalyte'),
    );
  }
}

enum PhysiologicalSex {
  male,
  female,
  unknown;

  String get storageValue => name;

  static PhysiologicalSex fromStorage(String value) {
    return PhysiologicalSex.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'physiologicalSex'),
    );
  }
}
