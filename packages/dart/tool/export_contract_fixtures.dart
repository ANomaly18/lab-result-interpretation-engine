import 'dart:convert';
import 'dart:io';

import '../lib/lhp_interpretation_engine.dart';

void main() {
  final engine = DeterministicInterpretationEngine();
  final resolver = DefaultRecommendationResolver();
  final cases = <Map<String, Object?>>[
    _case('uric-male-normal', MetricType.uricAcid, 35, 6.5),
    _case('uric-male-high', MetricType.uricAcid, 35, 7.1),
    _case(
      'glucose-fasting-low',
      MetricType.glucose,
      35,
      69,
      subtype: GlucoseSubtype.fasting.name,
    ),
    _case(
      'glucose-fasting-caution',
      MetricType.glucose,
      35,
      110,
      subtype: GlucoseSubtype.fasting.name,
    ),
    _case(
      'glucose-random-high',
      MetricType.glucose,
      35,
      205,
      subtype: GlucoseSubtype.random.name,
    ),
    _case(
      'hemoglobin-female-low',
      MetricType.hemoglobin,
      32,
      11.5,
      sex: PhysiologicalSex.female,
    ),
    _case(
      'blood-pressure-normal',
      MetricType.bloodPressure,
      45,
      120,
      value2: 80,
    ),
    _case(
      'blood-pressure-high',
      MetricType.bloodPressure,
      45,
      181,
      value2: 111,
    ),
    _case(
      'bmi-normal',
      MetricType.bmi,
      30,
      170,
      value2: 60,
    ),
    _case(
      'bmi-child-fallback',
      MetricType.bmi,
      12,
      150,
      value2: 50,
    ),
    _case(
      'lipid-total-high',
      MetricType.lipids,
      40,
      245,
      subtype: LipidAnalyte.total.name,
    ),
    _case(
      'lipid-panel-mixed',
      MetricType.lipids,
      40,
      180,
      value2: 165,
      value3: 35,
      value4: 220,
    ),
  ];

  for (final item in cases) {
    final context = item['context']! as Map<String, Object?>;
    final measurement = item['measurement']! as Map<String, Object?>;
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
    final guidance = resolver.resolvePackages(
      result.recommendationPackageIds,
      actionLevel: result.actionLevel,
      status: result.status,
      outOfSupportedAgeRange: result.outOfSupportedAgeRange,
      metric: context['metric']! as String,
    );
    item['expected'] = {
      'matchedRuleId': result.matchedRuleId,
      'status': result.status.name,
      'actionLevel': result.actionLevel.name,
      'summaryKey': result.summaryKey,
      'recommendationPackageIds': result.recommendationPackageIds,
      'sourceIds': result.sourceIds,
      'outOfSupportedAgeRange': result.outOfSupportedAgeRange,
      'fallbackNoteKey': result.fallbackNoteKey,
      'facts': result.facts,
      'guidance': {
        'highestActionLevel': guidance.highestActionLevel.name,
        'isUrgentSafetyMode': guidance.isUrgentSafetyMode,
        'itemKeys': guidance.items.map((entry) => entry.key).toList(),
        'objectAdviceKeys':
            guidance.objectAdvices.map((entry) => entry.key).toList(),
        'disclaimers': guidance.disclaimers,
      },
    };
  }

  final output = File('../../fixtures/interpretation-cases.json');
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(cases)}\n',
  );
}

Map<String, Object?> _case(
  String id,
  MetricType metric,
  int ageYears,
  double value1, {
  String? subtype,
  PhysiologicalSex sex = PhysiologicalSex.male,
  double? value2,
  double? value3,
  double? value4,
}) => {
  'id': id,
  'context': {
    'metric': metric.name,
    if (subtype != null) 'subtype': subtype,
    'sex': sex.name,
    'ageYears': ageYears,
    'interpretedAtMs': 0,
  },
  'measurement': {
    'value1': value1,
    if (value2 != null) 'value2': value2,
    if (value3 != null) 'value3': value3,
    if (value4 != null) 'value4': value4,
  },
};
