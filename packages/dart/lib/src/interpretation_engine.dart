import 'interpretation_enums.dart';
import 'metric_type.dart';
import 'rule_models.dart';
import 'version.dart';
import 'clinical_ruleset_2026.dart';
import 'blood_pressure.dart';
import 'body_mass.dart';
import 'technical_validation.dart';

abstract interface class InterpretationEngine {
  InterpretationResult evaluate({
    required MeasurementContext context,
    required CanonicalMeasurement measurement,
    RuleSetVersion ruleSetVersion = RuleSetVersion.clinical2026_1,
  });
}

class DeterministicInterpretationEngine implements InterpretationEngine {
  DeterministicInterpretationEngine({RuleSet? ruleSet})
    : _ruleSet = ruleSet ?? ClinicalRuleset2026.build();

  final RuleSet _ruleSet;

  RuleSet get ruleSet => _ruleSet;

  @override
  InterpretationResult evaluate({
    required MeasurementContext context,
    required CanonicalMeasurement measurement,
    RuleSetVersion ruleSetVersion = RuleSetVersion.clinical2026_1,
  }) {
    if (ruleSetVersion.value != _ruleSet.version) {
      throw StateError(
        'unsupported rule set ${ruleSetVersion.value}; loaded ${_ruleSet.version}',
      );
    }
    if (context.sex == PhysiologicalSex.unknown) {
      throw ArgumentError('physiological sex required for interpretation');
    }
    _validateInput(context, measurement);

    return switch (context.metric) {
      MetricType.bloodPressure => _evaluateBloodPressure(context, measurement),
      MetricType.bmi => _evaluateBmi(context, measurement),
      MetricType.lipids => _evaluateLipids(context, measurement),
      MetricType.uricAcid ||
      MetricType.glucose ||
      MetricType.hemoglobin => _evaluateSingleValue(context, measurement),
    };
  }

  void _validateInput(
    MeasurementContext context,
    CanonicalMeasurement measurement,
  ) {
    if (context.ageYears < 0 || context.ageYears > 130) {
      throw RangeError.range(context.ageYears, 0, 130, 'ageYears');
    }
    const validator = TechnicalValidator();
    TechnicalValidationResult result;
    switch (context.metric) {
      case MetricType.uricAcid:
      case MetricType.glucose:
      case MetricType.hemoglobin:
        result = validator.validateSingleValue(
          metric: context.metric,
          canonicalValue: measurement.value1,
        );
      case MetricType.lipids:
        final values = <TechnicalValidationResult>[
          validator.validateLipidMgDl(measurement.value1),
          if (measurement.value2 != null)
            validator.validateLipidMgDl(measurement.value2!),
          if (measurement.value3 != null)
            validator.validateLipidMgDl(measurement.value3!),
          if (measurement.value4 != null)
            validator.validateTriglyceridesMgDl(measurement.value4!),
        ];
        result = values.firstWhere(
          (item) => !item.isValid,
          orElse: () => TechnicalValidationResult.ok,
        );
      case MetricType.bloodPressure:
        if (measurement.value2 == null) {
          throw ArgumentError('diastolic required for blood pressure');
        }
        result = validator.validateBloodPressure(
          BloodPressure(
            systolic: measurement.value1,
            diastolic: measurement.value2!,
          ),
        );
      case MetricType.bmi:
        if (measurement.value2 == null) {
          throw ArgumentError('weight required for BMI');
        }
        result = validator.validateBodyMass(
          BodyMass(heightCm: measurement.value1, weightKg: measurement.value2!),
        );
    }
    if (!result.isValid) {
      throw RangeError('invalid canonical input: ${result.errorCode}');
    }
  }

  InterpretationResult _evaluateSingleValue(
    MeasurementContext context,
    CanonicalMeasurement measurement,
  ) {
    final ageMeta = _ageFallback(context);
    final rules =
        _ruleSet
            .forMetric(context.metric, subtype: context.subtype)
            .where(
              (rule) => rule.matchesPopulation(
                sex: context.sex,
                ageYears: ageMeta.effectiveAgeYears,
              ),
            )
            .toList()
          ..sort((a, b) => b.priority.compareTo(a.priority));

    ClinicalRule? matched;
    for (final rule in rules) {
      if (rule.matchesValue(measurement.value1)) {
        matched = rule;
        break;
      }
    }

    if (matched == null) {
      throw StateError(
        'no rule matched for ${context.metric.name} value=${measurement.value1}',
      );
    }

    return _result(
      matched: matched,
      context: context,
      measurement: measurement,
      outOfSupportedAgeRange: ageMeta.outOfSupportedAgeRange,
      fallbackNoteKey: ageMeta.fallbackNoteKey,
      extraFacts: {if (context.subtype != null) 'subtype': context.subtype},
    );
  }

  InterpretationResult _evaluateBloodPressure(
    MeasurementContext context,
    CanonicalMeasurement measurement,
  ) {
    final systolic = measurement.value1;
    final diastolic = measurement.value2;
    if (diastolic == null) {
      throw ArgumentError('diastolic required for blood pressure');
    }

    final ageMeta = _ageFallback(context);
    final candidates = <({ClinicalRule rule, int severity})>[];

    void consider(ClinicalRule rule, bool condition, int severity) {
      if (condition) {
        candidates.add((rule: rule, severity: severity));
      }
    }

    // Severity and cut-offs live on ruleset BloodPressureCriteria (no literals).
    for (final rule in _ruleSet.forMetric(MetricType.bloodPressure)) {
      final criteria = rule.bloodPressure;
      if (criteria == null) continue;
      consider(rule, criteria.matches(systolic, diastolic), criteria.severity);
    }

    if (candidates.isEmpty) {
      throw StateError('no BP rule for $systolic/$diastolic');
    }

    candidates.sort((a, b) => b.severity.compareTo(a.severity));
    final matched = candidates.first.rule;

    return _result(
      matched: matched,
      context: context,
      measurement: measurement,
      outOfSupportedAgeRange: ageMeta.outOfSupportedAgeRange,
      fallbackNoteKey: ageMeta.fallbackNoteKey,
      extraFacts: {
        'systolic': systolic,
        'diastolic': diastolic,
        'worstComponent': _bpWorstComponent(systolic, diastolic, matched.id),
      },
    );
  }

  InterpretationResult _evaluateBmi(
    MeasurementContext context,
    CanonicalMeasurement measurement,
  ) {
    final heightCm = measurement.value1;
    final weightKg = measurement.value2;
    if (weightKg == null) {
      throw ArgumentError('weight required for BMI');
    }
    final meters = heightCm / 100.0;
    final bmi = weightKg / (meters * meters);
    final ageMeta = _ageFallback(context);

    final rules =
        _ruleSet
            .forMetric(MetricType.bmi)
            .where(
              (rule) => rule.matchesPopulation(
                sex: context.sex,
                ageYears: ageMeta.effectiveAgeYears,
              ),
            )
            .toList()
          ..sort((a, b) => b.priority.compareTo(a.priority));

    ClinicalRule? matched;
    for (final rule in rules) {
      if (rule.matchesValue(bmi)) {
        matched = rule;
        break;
      }
    }
    if (matched == null) {
      throw StateError('no BMI rule for $bmi');
    }

    return _result(
      matched: matched,
      context: context,
      measurement: measurement,
      outOfSupportedAgeRange: ageMeta.outOfSupportedAgeRange,
      fallbackNoteKey: ageMeta.fallbackNoteKey,
      extraFacts: {'heightCm': heightCm, 'weightKg': weightKg, 'bmi': bmi},
      overrideValue: bmi,
    );
  }

  InterpretationResult _evaluateLipids(
    MeasurementContext context,
    CanonicalMeasurement measurement,
  ) {
    // Total cholesterol remains the required primary analyte. When optional
    // LDL/HDL/triglycerides are supplied, each component is evaluated with its
    // own rule and the panel takes the highest action level.
    final total = measurement.value1;
    final ageMeta = _ageFallback(context);
    final subtype = context.subtype ?? 'total';

    // Explicit subtype calls are kept backward-compatible for import/tests.
    if (subtype != 'total') {
      final selectedValue = switch (subtype) {
        'ldl' => measurement.value2 ?? total,
        'hdl' => measurement.value3 ?? total,
        'triglycerides' => measurement.value4 ?? total,
        _ => total,
      };
      final selected = _evaluateLipidComponent(
        context: context,
        value: selectedValue,
        subtype: subtype,
        ageMeta: ageMeta,
      );
      return _result(
        matched: selected.rule,
        context: context,
        measurement: measurement,
        outOfSupportedAgeRange: ageMeta.outOfSupportedAgeRange,
        fallbackNoteKey: ageMeta.fallbackNoteKey,
        extraFacts: {
          'analyte': subtype,
          'components': [_componentFact(selected)],
        },
        overrideValue: selectedValue,
      );
    }

    final components = <_LipidComponentResult>[
      _evaluateLipidComponent(
        context: context,
        value: total,
        subtype: 'total',
        ageMeta: ageMeta,
      ),
      if (measurement.value2 != null)
        _evaluateLipidComponent(
          context: context,
          value: measurement.value2!,
          subtype: 'ldl',
          ageMeta: ageMeta,
        ),
      if (measurement.value3 != null)
        _evaluateLipidComponent(
          context: context,
          value: measurement.value3!,
          subtype: 'hdl',
          ageMeta: ageMeta,
        ),
      if (measurement.value4 != null)
        _evaluateLipidComponent(
          context: context,
          value: measurement.value4!,
          subtype: 'triglycerides',
          ageMeta: ageMeta,
        ),
    ];

    var overallAction = ActionLevel.highest(
      components.map((component) => component.rule.actionLevel),
    );
    if (ageMeta.outOfSupportedAgeRange &&
        overallAction.priority < ActionLevel.repeatOrConfirm.priority) {
      overallAction = ActionLevel.repeatOrConfirm;
    }
    final strongest = components.reduce(
      (best, next) =>
          _componentPriority(next) > _componentPriority(best) ? next : best,
    );
    final componentPackages = <String>{
      for (final component in components)
        ...component.rule.recommendationPackageIds,
    };
    final componentSources = <String>{
      for (final component in components) ...component.rule.sourceIds,
    };
    final componentSymptoms = <String>{
      for (final component in components) ...component.rule.symptomContentIds,
    };

    return InterpretationResult(
      ruleSetVersion: _ruleSet.version,
      matchedRuleId: components.first.rule.id,
      status: strongest.rule.status,
      actionLevel: overallAction,
      summaryKey: strongest.rule.summaryKey,
      facts: {
        'schemaVersion': AppVersions.factsSchema,
        'metric': context.metric.name,
        'ageYears': context.ageYears,
        'sex': context.sex.name,
        'value': total,
        if (measurement.value2 != null) 'value2': measurement.value2,
        if (measurement.value3 != null) 'value3': measurement.value3,
        if (measurement.value4 != null) 'value4': measurement.value4,
        'analyte': 'total',
        'components': components.map(_componentFact).toList(growable: false),
        'overallComponent': strongest.subtype,
        'reviewStatus': _ruleSet.reviewStatus,
      },
      symptomContentIds: componentSymptoms.toList(growable: false),
      recommendationPackageIds: componentPackages.toList(growable: false),
      sourceIds: componentSources.toList(growable: false),
      outOfSupportedAgeRange: ageMeta.outOfSupportedAgeRange,
      fallbackNoteKey: ageMeta.fallbackNoteKey,
    );
  }

  _LipidComponentResult _evaluateLipidComponent({
    required MeasurementContext context,
    required double value,
    required String subtype,
    required ({
      bool outOfSupportedAgeRange,
      String? fallbackNoteKey,
      int effectiveAgeYears,
    })
    ageMeta,
  }) {
    final rules =
        _ruleSet
            .forMetric(MetricType.lipids, subtype: subtype)
            .where(
              (rule) => rule.matchesPopulation(
                sex: context.sex,
                ageYears: ageMeta.effectiveAgeYears,
              ),
            )
            .toList()
          ..sort((a, b) => b.priority.compareTo(a.priority));
    for (final rule in rules) {
      if (rule.matchesValue(value)) {
        return _LipidComponentResult(
          subtype: subtype,
          value: value,
          rule: rule,
        );
      }
    }
    throw StateError('no lipid rule for subtype=$subtype value=$value');
  }

  Map<String, Object?> _componentFact(_LipidComponentResult component) => {
    'analyte': component.subtype,
    'value': component.value,
    'ruleId': component.rule.id,
    'status': component.rule.status.storageValue,
    'actionLevel': component.rule.actionLevel.storageValue,
    'summaryKey': component.rule.summaryKey,
    'recommendationPackageIds': component.rule.recommendationPackageIds,
    'sourceIds': component.rule.sourceIds,
  };

  int _componentPriority(_LipidComponentResult component) {
    final statusPriority = switch (component.rule.status) {
      InterpretationStatus.veryLow => 5,
      InterpretationStatus.high => 4,
      InterpretationStatus.low => 3,
      InterpretationStatus.caution => 2,
      InterpretationStatus.normal => 1,
    };
    return component.rule.actionLevel.priority * 10 + statusPriority;
  }

  InterpretationResult _result({
    required ClinicalRule matched,
    required MeasurementContext context,
    required CanonicalMeasurement measurement,
    required bool outOfSupportedAgeRange,
    String? fallbackNoteKey,
    Map<String, Object?> extraFacts = const {},
    double? overrideValue,
  }) {
    var action = matched.actionLevel;
    if (outOfSupportedAgeRange &&
        action.priority < ActionLevel.repeatOrConfirm.priority) {
      action = ActionLevel.repeatOrConfirm;
    }

    return InterpretationResult(
      ruleSetVersion: _ruleSet.version,
      matchedRuleId: matched.id,
      status: matched.status,
      actionLevel: action,
      summaryKey: matched.summaryKey,
      facts: {
        'schemaVersion': AppVersions.factsSchema,
        'metric': context.metric.name,
        'ageYears': context.ageYears,
        'sex': context.sex.name,
        'value': overrideValue ?? measurement.value1,
        if (measurement.value2 != null) 'value2': measurement.value2,
        'reviewStatus': _ruleSet.reviewStatus,
        ...extraFacts,
      },
      symptomContentIds: matched.symptomContentIds,
      recommendationPackageIds: matched.recommendationPackageIds,
      sourceIds: matched.sourceIds,
      outOfSupportedAgeRange: outOfSupportedAgeRange,
      fallbackNoteKey: fallbackNoteKey,
    );
  }

  ({
    bool outOfSupportedAgeRange,
    String? fallbackNoteKey,
    int effectiveAgeYears,
  })
  _ageFallback(MeasurementContext context) {
    final age = context.ageYears;
    final (supportedMin, fallbackAge) = switch (context.metric) {
      MetricType.uricAcid => (1, 1),
      MetricType.glucose => (18, 18),
      MetricType.bloodPressure => (18, 18),
      MetricType.hemoglobin => (5, 5),
      MetricType.lipids => (0, 0),
      MetricType.bmi => (18, 18),
    };

    final out = age < supportedMin;
    return (
      outOfSupportedAgeRange: out,
      fallbackNoteKey: out ? 'disclaimer.age_fallback' : null,
      effectiveAgeYears: out ? fallbackAge : age,
    );
  }

  String _bpWorstComponent(double systolic, double diastolic, String ruleId) {
    if (ruleId == 'RULE-BP-LOW') {
      if (systolic < 90 && diastolic < 60) return 'both';
      return systolic < 90 ? 'systolic' : 'diastolic';
    }
    if (ruleId.startsWith('RULE-BP-HIGH') || ruleId == 'RULE-BP-CAUTION') {
      // Prefer component that drives higher band.
      return _bpComponentSeverity(systolic, true) >=
              _bpComponentSeverity(diastolic, false)
          ? 'systolic'
          : 'diastolic';
    }
    return 'both';
  }

  int _bpComponentSeverity(double value, bool systolic) {
    if (systolic) {
      if (value >= 180) return 6;
      if (value >= 160) return 5;
      if (value >= 140) return 4;
      if (value >= 130) return 3;
      if (value >= 90) return 2;
      return 1;
    }
    if (value >= 110) return 6;
    if (value >= 100) return 5;
    if (value >= 90) return 4;
    if (value >= 85) return 3;
    if (value >= 60) return 2;
    return 1;
  }
}

class _LipidComponentResult {
  const _LipidComponentResult({
    required this.subtype,
    required this.value,
    required this.rule,
  });

  final String subtype;
  final double value;
  final ClinicalRule rule;
}
