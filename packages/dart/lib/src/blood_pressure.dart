class BloodPressure {
  const BloodPressure({required this.systolic, required this.diastolic});

  final double systolic;
  final double diastolic;

  bool get isValidShape => systolic > diastolic;

  @override
  bool operator ==(Object other) {
    return other is BloodPressure &&
        other.systolic == systolic &&
        other.diastolic == diastolic;
  }

  @override
  int get hashCode => Object.hash(systolic, diastolic);
}
