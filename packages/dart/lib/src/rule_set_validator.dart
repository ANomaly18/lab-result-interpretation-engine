import 'interpretation_enums.dart';
import 'metric_type.dart';
import 'rule_models.dart';

/// Static validation for deterministic rule packs.
///
/// The validator intentionally reports authoring defects before an engine is
/// shipped: invalid bounds, population gaps/overlaps, missing metadata, and
/// blood-pressure criteria that do not follow the dual-component contract.
class RuleSetValidator {
  const RuleSetValidator();

  RuleSetValidationReport validate(RuleSet ruleSet) {
    final issues = <RuleSetValidationIssue>[];
    final ids = <String>{};

    if (ruleSet.version.trim().isEmpty) {
      issues.add(
        const RuleSetValidationIssue(
          code: 'ruleset.missing_version',
          message: 'rule set version is required',
        ),
      );
    }
    if (ruleSet.effectiveDate.trim().isEmpty) {
      issues.add(
        const RuleSetValidationIssue(
          code: 'ruleset.missing_effective_date',
          message: 'effectiveDate is required',
        ),
      );
    }
    if (ruleSet.reviewStatus.trim().isEmpty) {
      issues.add(
        const RuleSetValidationIssue(
          code: 'ruleset.missing_review_status',
          message: 'reviewStatus is required',
        ),
      );
    }

    for (final rule in ruleSet.rules) {
      if (rule.id.trim().isEmpty) {
        _issue(
          issues,
          code: 'ruleset.missing_id',
          message: 'rule id is required',
          rule: rule,
        );
      } else if (!ids.add(rule.id)) {
        _issue(
          issues,
          code: 'ruleset.duplicate_id',
          message: 'duplicate rule id',
          rule: rule,
        );
      }

      if (rule.sourceIds.isEmpty) {
        _issue(
          issues,
          code: 'ruleset.missing_source',
          message: 'sourceIds required',
          rule: rule,
        );
      }
      for (final sourceId in rule.sourceIds) {
        if (!ruleSet.knownSourceIds.contains(sourceId)) {
          _issue(
            issues,
            code: 'ruleset.unknown_source',
            message: 'unknown source $sourceId',
            rule: rule,
          );
        }
      }

      if (rule.recommendationPackageIds.isEmpty) {
        _issue(
          issues,
          code: 'ruleset.missing_package',
          message: 'recommendationPackageIds required',
          rule: rule,
        );
      }
      for (final packageId in rule.recommendationPackageIds) {
        if (!ruleSet.knownPackageIds.contains(packageId)) {
          _issue(
            issues,
            code: 'ruleset.unknown_package',
            message: 'unknown package $packageId',
            rule: rule,
          );
        }
      }

      if (rule.metric == MetricType.bloodPressure) {
        _validateBloodPressureRule(rule, issues);
      } else {
        if (rule.bloodPressure != null) {
          _issue(
            issues,
            code: 'ruleset.bp_criteria_on_non_bp',
            message: 'blood-pressure criteria only apply to BP rules',
            rule: rule,
          );
        }
        final hasBound =
            rule.minValueInclusive != null ||
            rule.maxValueInclusive != null ||
            rule.minValueExclusive != null ||
            rule.maxValueExclusive != null;
        if (!hasBound) {
          _issue(
            issues,
            code: 'ruleset.missing_bounds',
            message: 'value bounds required',
            rule: rule,
          );
        }
        _validateScalarBounds(rule, issues);
      }

      if (rule.minAgeYears != null &&
          rule.maxAgeYearsInclusive != null &&
          rule.minAgeYears! > rule.maxAgeYearsInclusive!) {
        _issue(
          issues,
          code: 'ruleset.invalid_age_range',
          message: 'minAge > maxAge',
          rule: rule,
        );
      }
      if (rule.minAgeYears != null && rule.minAgeYears! < 0) {
        _issue(
          issues,
          code: 'ruleset.invalid_age_range',
          message: 'minAge must be non-negative',
          rule: rule,
        );
      }
      if (rule.sex == PhysiologicalSex.unknown) {
        _issue(
          issues,
          code: 'ruleset.unknown_sex',
          message: 'rules must not target unknown sex',
          rule: rule,
        );
      }
      final ruleText = '${rule.id} ${rule.summaryKey}'.toLowerCase();
      if (ruleText.contains('pregnan') || ruleText.contains('hamil')) {
        _issue(
          issues,
          code: 'ruleset.pregnancy_rule',
          message: 'pregnancy-specific rules are outside the supported scope',
          rule: rule,
        );
      }
    }

    _validateAgeCoverage(ruleSet.rules, issues);
    _validateValueCoverage(ruleSet.rules, issues);

    return RuleSetValidationReport(issues: issues);
  }

  void _validateScalarBounds(
    ClinicalRule rule,
    List<RuleSetValidationIssue> issues,
  ) {
    final min = _lowerBound(rule);
    final max = _upperBound(rule);
    if (rule.minValueInclusive != null && rule.minValueExclusive != null) {
      _issue(
        issues,
        code: 'ruleset.ambiguous_min_bound',
        message: 'both inclusive and exclusive minimum bounds are set',
        rule: rule,
      );
    }
    if (rule.maxValueInclusive != null && rule.maxValueExclusive != null) {
      _issue(
        issues,
        code: 'ruleset.ambiguous_max_bound',
        message: 'both inclusive and exclusive maximum bounds are set',
        rule: rule,
      );
    }
    if (min != null &&
        max != null &&
        (min.value > max.value ||
            (min.value == max.value && (!min.inclusive || !max.inclusive)))) {
      _issue(
        issues,
        code: 'ruleset.unreachable_rule',
        message: 'value bounds describe an empty interval',
        rule: rule,
      );
    }
  }

  void _validateBloodPressureRule(
    ClinicalRule rule,
    List<RuleSetValidationIssue> issues,
  ) {
    final criteria = rule.bloodPressure;
    if (criteria == null) {
      _issue(
        issues,
        code: 'ruleset.bp_missing_criteria',
        message: 'blood-pressure rule requires dual-component criteria',
        rule: rule,
      );
      return;
    }
    if (rule.minValueInclusive != null ||
        rule.maxValueInclusive != null ||
        rule.minValueExclusive != null ||
        rule.maxValueExclusive != null) {
      _issue(
        issues,
        code: 'ruleset.bp_scalar_bounds',
        message: 'blood-pressure rules must use dual-component criteria',
        rule: rule,
      );
    }
    if (criteria.severity < 0) {
      _issue(
        issues,
        code: 'ruleset.bp_invalid_severity',
        message: 'blood-pressure severity must be non-negative',
        rule: rule,
      );
    }
    _validateCriteriaBounds(rule, criteria, issues);
    if (rule.status == InterpretationStatus.normal &&
        !criteria.requireBothComponents) {
      _issue(
        issues,
        code: 'ruleset.bp_normal_requires_both',
        message: 'normal BP classification must require both components',
        rule: rule,
      );
    }
  }

  void _validateCriteriaBounds(
    ClinicalRule rule,
    BloodPressureCriteria criteria,
    List<RuleSetValidationIssue> issues,
  ) {
    void check(
      String component,
      double? minInclusive,
      double? minExclusive,
      double? maxInclusive,
      double? maxExclusive,
    ) {
      if (minInclusive != null && minExclusive != null) {
        _issue(
          issues,
          code: 'ruleset.bp_ambiguous_bound',
          message: '$component has inclusive and exclusive minimum bounds',
          rule: rule,
        );
      }
      if (maxInclusive != null && maxExclusive != null) {
        _issue(
          issues,
          code: 'ruleset.bp_ambiguous_bound',
          message: '$component has inclusive and exclusive maximum bounds',
          rule: rule,
        );
      }
      final min = minInclusive ?? minExclusive;
      final max = maxInclusive ?? maxExclusive;
      if (min != null && max != null && min > max) {
        _issue(
          issues,
          code: 'ruleset.bp_unreachable',
          message: '$component bounds describe an empty interval',
          rule: rule,
        );
      }
    }

    check(
      'systolic',
      criteria.sysMinInclusive,
      criteria.sysMinExclusive,
      criteria.sysMaxInclusive,
      criteria.sysMaxExclusive,
    );
    check(
      'diastolic',
      criteria.diaMinInclusive,
      criteria.diaMinExclusive,
      criteria.diaMaxInclusive,
      criteria.diaMaxExclusive,
    );
  }

  void _validateAgeCoverage(
    List<ClinicalRule> rules,
    List<RuleSetValidationIssue> issues,
  ) {
    final groups = <String, List<ClinicalRule>>{};
    for (final rule in rules.where(
      (rule) => rule.metric != MetricType.bloodPressure,
    )) {
      final key =
          '${rule.metric.name}|${rule.subtype ?? '*'}|${rule.sex?.name ?? '*'}';
      (groups[key] ??= []).add(rule);
    }
    for (final entries in groups.entries) {
      final unique = <String, ClinicalRule>{
        for (final rule in entries.value)
          '${rule.minAgeYears ?? '*'}|${rule.maxAgeYearsInclusive ?? '*'}':
              rule,
      };
      final sorted = [...unique.values]
        ..sort((a, b) => (a.minAgeYears ?? 0).compareTo(b.minAgeYears ?? 0));
      for (var i = 1; i < sorted.length; i++) {
        final previous = sorted[i - 1];
        final current = sorted[i];
        final previousMax = previous.maxAgeYearsInclusive;
        final currentMin = current.minAgeYears ?? 0;
        if (previousMax != null && currentMin <= previousMax) {
          _issue(
            issues,
            code: 'ruleset.age_overlap',
            message: 'age ranges overlap in population ${entries.key}',
            rule: current,
          );
        } else if (previousMax != null && currentMin > previousMax + 1) {
          _issue(
            issues,
            code: 'ruleset.age_gap',
            message: 'age ranges have a gap in population ${entries.key}',
            rule: current,
          );
        }
      }
    }
  }

  void _validateValueCoverage(
    List<ClinicalRule> rules,
    List<RuleSetValidationIssue> issues,
  ) {
    final groups = <String, List<ClinicalRule>>{};
    for (final rule in rules.where(
      (rule) => rule.metric != MetricType.bloodPressure,
    )) {
      final key = [
        rule.metric.name,
        rule.subtype ?? '*',
        rule.sex?.name ?? '*',
        rule.minAgeYears?.toString() ?? '*',
        rule.maxAgeYearsInclusive?.toString() ?? '*',
      ].join('|');
      (groups[key] ??= []).add(rule);
    }

    for (final entries in groups.entries) {
      final intervals = <_RuleInterval>[];
      for (final rule in entries.value) {
        final lower = _lowerBound(rule);
        final upper = _upperBound(rule);
        if (lower != null &&
            upper != null &&
            (lower.value > upper.value ||
                (lower.value == upper.value &&
                    (!lower.inclusive || !upper.inclusive)))) {
          continue;
        }
        intervals.add(_RuleInterval(rule: rule, lower: lower, upper: upper));
      }
      intervals.sort((a, b) {
        if (a.lower == null && b.lower == null) return 0;
        if (a.lower == null) return -1;
        if (b.lower == null) return 1;
        return a.lower!.value.compareTo(b.lower!.value);
      });
      for (var i = 1; i < intervals.length; i++) {
        final previous = intervals[i - 1];
        final current = intervals[i];
        if (_overlaps(previous, current)) {
          _issue(
            issues,
            code: 'ruleset.value_overlap',
            message: 'value intervals overlap in population ${entries.key}',
            rule: current.rule,
          );
        } else if (_hasGap(previous, current)) {
          _issue(
            issues,
            code: 'ruleset.value_gap',
            message: 'value intervals have a gap in population ${entries.key}',
            rule: current.rule,
          );
        }
      }
    }
  }

  _RuleBound? _lowerBound(ClinicalRule rule) {
    if (rule.minValueInclusive != null) {
      return _RuleBound(rule.minValueInclusive!, true);
    }
    if (rule.minValueExclusive != null) {
      return _RuleBound(rule.minValueExclusive!, false);
    }
    return null;
  }

  _RuleBound? _upperBound(ClinicalRule rule) {
    if (rule.maxValueInclusive != null) {
      return _RuleBound(rule.maxValueInclusive!, true);
    }
    if (rule.maxValueExclusive != null) {
      return _RuleBound(rule.maxValueExclusive!, false);
    }
    return null;
  }

  bool _overlaps(_RuleInterval previous, _RuleInterval current) {
    if (previous.upper == null || current.lower == null) return true;
    if (previous.upper!.value > current.lower!.value) return true;
    if (previous.upper!.value < current.lower!.value) return false;
    return previous.upper!.inclusive && current.lower!.inclusive;
  }

  bool _hasGap(_RuleInterval previous, _RuleInterval current) {
    if (previous.upper == null || current.lower == null) return false;
    if (previous.upper!.value < current.lower!.value) return true;
    if (previous.upper!.value > current.lower!.value) return false;
    return !previous.upper!.inclusive && !current.lower!.inclusive;
  }

  void _issue(
    List<RuleSetValidationIssue> issues, {
    required String code,
    required String message,
    required ClinicalRule rule,
  }) {
    issues.add(
      RuleSetValidationIssue(code: code, message: message, ruleId: rule.id),
    );
  }
}

class _RuleBound {
  const _RuleBound(this.value, this.inclusive);

  final double value;
  final bool inclusive;
}

class _RuleInterval {
  const _RuleInterval({required this.rule, this.lower, this.upper});

  final ClinicalRule rule;
  final _RuleBound? lower;
  final _RuleBound? upper;
}
