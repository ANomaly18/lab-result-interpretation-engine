import 'metric_type.dart';
import 'interpretation_enums.dart';
import 'version.dart';

class RuleSetVersion {
  const RuleSetVersion(this.value);

  final String value;

  static const clinical2026_1 = RuleSetVersion(AppVersions.ruleSet);

  @override
  String toString() => value;
}

class MeasurementContext {
  const MeasurementContext({
    required this.metric,
    this.subtype,
    required this.sex,
    required this.ageYears,
    required this.interpretedAtMs,
  });

  final MetricType metric;
  final String? subtype;
  final PhysiologicalSex sex;
  final int ageYears;
  final int interpretedAtMs;
}

class CanonicalMeasurement {
  const CanonicalMeasurement({
    required this.value1,
    this.value2,
    this.value3,
    this.value4,
  });

  /// Primary: single analyte / systolic / height cm / total cholesterol.
  final double value1;

  /// Secondary: diastolic / weight kg / LDL.
  final double? value2;

  /// HDL for lipid panel.
  final double? value3;

  /// Triglycerides for lipid panel.
  final double? value4;
}

class InterpretationResult {
  const InterpretationResult({
    required this.ruleSetVersion,
    required this.matchedRuleId,
    required this.status,
    required this.actionLevel,
    required this.summaryKey,
    required this.facts,
    required this.symptomContentIds,
    required this.recommendationPackageIds,
    required this.sourceIds,
    required this.outOfSupportedAgeRange,
    this.fallbackNoteKey,
  });

  final String ruleSetVersion;
  final String matchedRuleId;
  final InterpretationStatus status;
  final ActionLevel actionLevel;
  final String summaryKey;
  final Map<String, Object?> facts;
  final List<String> symptomContentIds;
  final List<String> recommendationPackageIds;
  final List<String> sourceIds;
  final bool outOfSupportedAgeRange;
  final String? fallbackNoteKey;
}

/// Dual-component blood-pressure matching (worst-component OR / normal AND).
///
/// Numeric cut-offs must stay aligned with CLINICAL_TRACEABILITY.md.
class BloodPressureCriteria {
  const BloodPressureCriteria({
    required this.severity,
    required this.requireBothComponents,
    this.sysMinInclusive,
    this.sysMaxInclusive,
    this.sysMinExclusive,
    this.sysMaxExclusive,
    this.diaMinInclusive,
    this.diaMaxInclusive,
    this.diaMinExclusive,
    this.diaMaxExclusive,
  });

  final int severity;
  final bool requireBothComponents;
  final double? sysMinInclusive;
  final double? sysMaxInclusive;
  final double? sysMinExclusive;
  final double? sysMaxExclusive;
  final double? diaMinInclusive;
  final double? diaMaxInclusive;
  final double? diaMinExclusive;
  final double? diaMaxExclusive;

  bool matches(double systolic, double diastolic) {
    final sysOk = _inRange(
      systolic,
      minInclusive: sysMinInclusive,
      maxInclusive: sysMaxInclusive,
      minExclusive: sysMinExclusive,
      maxExclusive: sysMaxExclusive,
    );
    final diaOk = _inRange(
      diastolic,
      minInclusive: diaMinInclusive,
      maxInclusive: diaMaxInclusive,
      minExclusive: diaMinExclusive,
      maxExclusive: diaMaxExclusive,
    );
    return requireBothComponents ? (sysOk && diaOk) : (sysOk || diaOk);
  }

  static bool _inRange(
    double value, {
    double? minInclusive,
    double? maxInclusive,
    double? minExclusive,
    double? maxExclusive,
  }) {
    if (minInclusive != null && value < minInclusive) return false;
    if (maxInclusive != null && value > maxInclusive) return false;
    if (minExclusive != null && value <= minExclusive) return false;
    if (maxExclusive != null && value >= maxExclusive) return false;
    return true;
  }
}

class ClinicalRule {
  const ClinicalRule({
    required this.id,
    required this.metric,
    this.subtype,
    this.sex,
    this.minAgeYears,
    this.maxAgeYearsInclusive,
    required this.status,
    required this.actionLevel,
    required this.summaryKey,
    required this.recommendationPackageIds,
    required this.sourceIds,
    this.symptomContentIds = const [],
    this.minValueInclusive,
    this.maxValueInclusive,
    this.minValueExclusive,
    this.maxValueExclusive,
    this.priority = 0,
    this.bloodPressure,
  });

  final String id;
  final MetricType metric;
  final String? subtype;
  final PhysiologicalSex? sex;
  final int? minAgeYears;
  final int? maxAgeYearsInclusive;
  final InterpretationStatus status;
  final ActionLevel actionLevel;
  final String summaryKey;
  final List<String> recommendationPackageIds;
  final List<String> sourceIds;
  final List<String> symptomContentIds;
  final double? minValueInclusive;
  final double? maxValueInclusive;
  final double? minValueExclusive;
  final double? maxValueExclusive;
  final int priority;

  /// Present only for blood-pressure rules (dual-component match).
  final BloodPressureCriteria? bloodPressure;

  bool matchesPopulation({
    required PhysiologicalSex sex,
    required int ageYears,
  }) {
    if (this.sex != null &&
        this.sex != PhysiologicalSex.unknown &&
        this.sex != sex &&
        sex != PhysiologicalSex.unknown) {
      return false;
    }
    if (minAgeYears != null && ageYears < minAgeYears!) return false;
    if (maxAgeYearsInclusive != null && ageYears > maxAgeYearsInclusive!) {
      return false;
    }
    return true;
  }

  bool matchesValue(double value) {
    if (minValueInclusive != null && value < minValueInclusive!) return false;
    if (maxValueInclusive != null && value > maxValueInclusive!) return false;
    if (minValueExclusive != null && value <= minValueExclusive!) return false;
    if (maxValueExclusive != null && value >= maxValueExclusive!) return false;
    return true;
  }
}

class RuleSet {
  const RuleSet({
    required this.version,
    required this.effectiveDate,
    required this.reviewStatus,
    required this.rules,
    required this.knownSourceIds,
    required this.knownPackageIds,
  });

  final String version;
  final String effectiveDate;
  final String reviewStatus;
  final List<ClinicalRule> rules;
  final Set<String> knownSourceIds;
  final Set<String> knownPackageIds;

  List<ClinicalRule> forMetric(MetricType metric, {String? subtype}) {
    return rules.where((rule) {
      if (rule.metric != metric) return false;
      if (subtype == null) return rule.subtype == null;
      return rule.subtype == null || rule.subtype == subtype;
    }).toList();
  }
}

class RuleSetValidationIssue {
  const RuleSetValidationIssue({
    required this.code,
    required this.message,
    this.ruleId,
  });

  final String code;
  final String message;
  final String? ruleId;
}

class RuleSetValidationReport {
  const RuleSetValidationReport({required this.issues});

  final List<RuleSetValidationIssue> issues;

  bool get isValid => issues.isEmpty;
}
