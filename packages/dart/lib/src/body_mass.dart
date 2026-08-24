class BodyMass {
  const BodyMass({required this.heightCm, required this.weightKg});

  final double heightCm;
  final double weightKg;

  /// BMI = weightKg / (heightCm / 100)^2
  double get bmi {
    final meters = heightCm / 100.0;
    if (meters <= 0) {
      throw StateError('height must be positive');
    }
    return weightKg / (meters * meters);
  }

  @override
  bool operator ==(Object other) {
    return other is BodyMass &&
        other.heightCm == heightCm &&
        other.weightKg == weightKg;
  }

  @override
  int get hashCode => Object.hash(heightCm, weightKg);
}
