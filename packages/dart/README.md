# Dart package

Dart and Flutter implementation of the deterministic lab-result interpretation and recommendation engine.

```dart
final result = DeterministicInterpretationEngine().evaluate(
  context: const MeasurementContext(
    metric: MetricType.glucose,
    subtype: 'fasting',
    sex: PhysiologicalSex.male,
    ageYears: 35,
    interpretedAtMs: 0,
  ),
  measurement: const CanonicalMeasurement(value1: 126),
);
```

Run `dart analyze` and `dart test` from this directory. The repository remains `clinical-review-required`; read the repository-level medical safety and traceability documents before integration.
