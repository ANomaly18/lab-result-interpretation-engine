import 'package:lhp_interpretation_engine/lhp_interpretation_engine.dart';
import 'package:test/test.dart';

void main() {
  final engine = DeterministicInterpretationEngine();
  const validator = RuleSetValidator();

  MeasurementContext ctx({
    required MetricType metric,
    String? subtype,
    PhysiologicalSex sex = PhysiologicalSex.male,
    int ageYears = 30,
  }) {
    return MeasurementContext(
      metric: metric,
      subtype: subtype,
      sex: sex,
      ageYears: ageYears,
      interpretedAtMs: 0,
    );
  }

  test('ruleset validates without unknown sources/packages', () {
    final report = validator.validate(ClinicalRuleset2026.build());
    expect(report.isValid, isTrue, reason: report.issues.toString());
  });

  group('glucose fasting boundaries', () {
    test('<54 veryLow urgent', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
        measurement: const CanonicalMeasurement(value1: 53.999),
      );
      expect(r.matchedRuleId, 'RULE-GLU-ANY-VERY-LOW');
      expect(r.status, InterpretationStatus.veryLow);
      expect(r.actionLevel, ActionLevel.urgentCare);
    });

    test('54 low', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
        measurement: const CanonicalMeasurement(value1: 54),
      );
      expect(r.matchedRuleId, 'RULE-GLU-ANY-LOW');
      expect(r.status, InterpretationStatus.low);
    });

    test('69 low, 70 normal', () {
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
              measurement: const CanonicalMeasurement(value1: 69),
            )
            .status,
        InterpretationStatus.low,
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
              measurement: const CanonicalMeasurement(value1: 70),
            )
            .matchedRuleId,
        'RULE-GLU-FAST-NORMAL',
      );
    });

    test('99 normal, 100 caution, 125 caution, 126 high', () {
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
              measurement: const CanonicalMeasurement(value1: 99),
            )
            .status,
        InterpretationStatus.normal,
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
              measurement: const CanonicalMeasurement(value1: 100),
            )
            .matchedRuleId,
        'RULE-GLU-FAST-CAUTION',
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
              measurement: const CanonicalMeasurement(value1: 125),
            )
            .status,
        InterpretationStatus.caution,
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.glucose, subtype: 'fasting'),
              measurement: const CanonicalMeasurement(value1: 126),
            )
            .matchedRuleId,
        'RULE-GLU-FAST-HIGH',
      );
    });
  });

  group('blood pressure worst component', () {
    test('150/105 is G2', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.bloodPressure),
        measurement: const CanonicalMeasurement(value1: 150, value2: 105),
      );
      expect(r.matchedRuleId, 'RULE-BP-HIGH-G2');
      expect(r.status, InterpretationStatus.high);
    });

    test('125/55 is low', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.bloodPressure),
        measurement: const CanonicalMeasurement(value1: 125, value2: 55),
      );
      expect(r.matchedRuleId, 'RULE-BP-LOW');
    });

    test('boundaries 129/84 normal, 130/84 caution, 140/90 G1, 180/110 G3', () {
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.bloodPressure),
              measurement: const CanonicalMeasurement(value1: 129, value2: 84),
            )
            .matchedRuleId,
        'RULE-BP-NORMAL',
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.bloodPressure),
              measurement: const CanonicalMeasurement(value1: 130, value2: 84),
            )
            .matchedRuleId,
        'RULE-BP-CAUTION',
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.bloodPressure),
              measurement: const CanonicalMeasurement(value1: 140, value2: 90),
            )
            .matchedRuleId,
        'RULE-BP-HIGH-G1',
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.bloodPressure),
              measurement: const CanonicalMeasurement(value1: 180, value2: 110),
            )
            .matchedRuleId,
        'RULE-BP-HIGH-G3',
      );
    });
  });

  group('BMI Asia-Pacific', () {
    test('22.9 normal, 23 caution, 25 high, 30 high2', () {
      InterpretationResult eval(double height, double weight) {
        return engine.evaluate(
          context: ctx(metric: MetricType.bmi),
          measurement: CanonicalMeasurement(value1: height, value2: weight),
        );
      }

      // 170cm / 66.121 kg ~= 22.9
      expect(eval(170, 66.121).status, InterpretationStatus.normal);
      // ~23.0
      expect(eval(170, 66.47).matchedRuleId, 'RULE-BMI-ADULT-CAUTION');
      // ~25.0
      expect(eval(170, 72.25).matchedRuleId, 'RULE-BMI-ADULT-HIGH-1');
      // ~30.0
      expect(eval(170, 86.7).matchedRuleId, 'RULE-BMI-ADULT-HIGH-2');
    });

    test('under 18 sets age fallback flag', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.bmi, ageYears: 12),
        measurement: const CanonicalMeasurement(value1: 150, value2: 40),
      );
      expect(r.outOfSupportedAgeRange, isTrue);
      expect(r.fallbackNoteKey, 'disclaimer.age_fallback');
      expect(
        r.actionLevel.priority >= ActionLevel.repeatOrConfirm.priority,
        isTrue,
      );
    });
  });

  group('uric acid adult male', () {
    test('8.0 normal, 8.0001 high', () {
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.uricAcid, ageYears: 30),
              measurement: const CanonicalMeasurement(value1: 8.0),
            )
            .status,
        InterpretationStatus.normal,
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.uricAcid, ageYears: 30),
              measurement: const CanonicalMeasurement(value1: 8.0001),
            )
            .status,
        InterpretationStatus.high,
      );
    });
  });

  group('lipids total adult', () {
    test('199 normal, 200 caution, 240 high', () {
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.lipids, subtype: 'total'),
              measurement: const CanonicalMeasurement(value1: 199),
            )
            .status,
        InterpretationStatus.normal,
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.lipids, subtype: 'total'),
              measurement: const CanonicalMeasurement(value1: 200),
            )
            .status,
        InterpretationStatus.caution,
      );
      expect(
        engine
            .evaluate(
              context: ctx(metric: MetricType.lipids, subtype: 'total'),
              measurement: const CanonicalMeasurement(value1: 240),
            )
            .status,
        InterpretationStatus.high,
      );
    });

    test('combined personal panel aggregates every abnormal component', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.lipids, subtype: 'total'),
        measurement: const CanonicalMeasurement(
          value1: 180,
          value2: 145,
          value3: 38,
          value4: 210,
        ),
      );

      expect(r.status, InterpretationStatus.high);
      expect(r.actionLevel, ActionLevel.clinicalReview);
      expect(r.recommendationPackageIds, contains('NUT-LIPID-HIGH'));
      final components = r.facts['components']! as List<Object?>;
      expect(components, hasLength(4));
      expect(
        components.map((item) => (item as Map)['analyte']),
        containsAll(<String>['total', 'ldl', 'hdl', 'triglycerides']),
      );
    });

    test('pediatric optional lipid components use pediatric bands', () {
      final r = engine.evaluate(
        context: ctx(metric: MetricType.lipids, subtype: 'total', ageYears: 10),
        measurement: const CanonicalMeasurement(
          value1: 160,
          value2: 115,
          value3: 45,
          value4: 130,
        ),
      );

      expect(r.actionLevel, ActionLevel.clinicalReview);
      final components = r.facts['components']! as List<Object?>;
      expect(
        components.map((item) => (item as Map)['ruleId']),
        containsAll(<String>[
          'RULE-TC-PED-NORMAL',
          'RULE-LDL-PED-CAUTION',
          'RULE-HDL-PED-LOW',
          'RULE-TG-PED-10-19-HIGH',
        ]),
      );
    });
  });

  group('hemoglobin adult', () {
    test('male normal and severe', () {
      expect(
        engine
            .evaluate(
              context: ctx(
                metric: MetricType.hemoglobin,
                sex: PhysiologicalSex.male,
              ),
              measurement: const CanonicalMeasurement(value1: 14.0),
            )
            .status,
        InterpretationStatus.normal,
      );
      expect(
        engine
            .evaluate(
              context: ctx(
                metric: MetricType.hemoglobin,
                sex: PhysiologicalSex.male,
              ),
              measurement: const CanonicalMeasurement(value1: 7.9),
            )
            .status,
        InterpretationStatus.veryLow,
      );
    });
  });
}
