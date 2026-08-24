import 'dart:convert';
import 'dart:io';

import 'package:lhp_interpretation_engine/lhp_interpretation_engine.dart';
import 'package:test/test.dart';

void main() {
  test('matches every shared JavaScript contract case', () {
    final fixtures =
        jsonDecode(
              File(
                '../../fixtures/interpretation-cases.json',
              ).readAsStringSync(),
            )
            as List<Object?>;
    final engine = DeterministicInterpretationEngine();
    final resolver = DefaultRecommendationResolver();

    for (final raw in fixtures) {
      final fixture = raw! as Map<String, Object?>;
      final context = fixture['context']! as Map<String, Object?>;
      final measurement = fixture['measurement']! as Map<String, Object?>;
      final expected = fixture['expected']! as Map<String, Object?>;
      final result = engine.evaluate(
        context: MeasurementContext(
          metric: MetricType.values.byName(context['metric']! as String),
          subtype: context['subtype'] as String?,
          sex: PhysiologicalSex.values.byName(context['sex']! as String),
          ageYears: context['ageYears']! as int,
          interpretedAtMs: context['interpretedAtMs']! as int,
        ),
        measurement: CanonicalMeasurement(
          value1: (measurement['value1']! as num).toDouble(),
          value2: (measurement['value2'] as num?)?.toDouble(),
          value3: (measurement['value3'] as num?)?.toDouble(),
          value4: (measurement['value4'] as num?)?.toDouble(),
        ),
      );
      expect(result.matchedRuleId, expected['matchedRuleId'], reason: fixture['id'] as String);
      expect(result.status.name, expected['status'], reason: fixture['id'] as String);
      expect(result.actionLevel.name, expected['actionLevel'], reason: fixture['id'] as String);
      expect(result.summaryKey, expected['summaryKey'], reason: fixture['id'] as String);
      expect(result.recommendationPackageIds, expected['recommendationPackageIds']);
      expect(result.sourceIds, expected['sourceIds']);
      expect(result.outOfSupportedAgeRange, expected['outOfSupportedAgeRange']);
      expect(result.fallbackNoteKey, expected['fallbackNoteKey']);
      expect(result.facts, expected['facts']);

      final guidance = resolver.resolvePackages(
        result.recommendationPackageIds,
        actionLevel: result.actionLevel,
        status: result.status,
        outOfSupportedAgeRange: result.outOfSupportedAgeRange,
        metric: context['metric']! as String,
      );
      final expectedGuidance = expected['guidance']! as Map<String, Object?>;
      expect(guidance.highestActionLevel.name, expectedGuidance['highestActionLevel']);
      expect(guidance.isUrgentSafetyMode, expectedGuidance['isUrgentSafetyMode']);
      expect(guidance.items.map((item) => item.key), expectedGuidance['itemKeys']);
      expect(
        guidance.objectAdvices.map((item) => item.key),
        expectedGuidance['objectAdviceKeys'],
      );
      expect(guidance.disclaimers, expectedGuidance['disclaimers']);
    }
  });
}
