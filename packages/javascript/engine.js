import {
  ACTION_PRIORITY,
  ActionLevel,
  InterpretationStatus,
  LipidAnalyte,
  MetricType,
  PhysiologicalSex,
  highestActionLevel,
  requireEnum,
} from './constants.js';
import { AppVersions, clinicalRuleSet } from './data-access.js';
import { BloodPressure, BodyMass } from './models.js';
import { TechnicalValidationOk, TechnicalValidator } from './validation.js';

const STATUS_PRIORITY = Object.freeze({
  [InterpretationStatus.VERY_LOW]: 5,
  [InterpretationStatus.HIGH]: 4,
  [InterpretationStatus.LOW]: 3,
  [InterpretationStatus.CAUTION]: 2,
  [InterpretationStatus.NORMAL]: 1,
});

function deepFreeze(value) {
  if (value && typeof value === 'object' && !Object.isFrozen(value)) {
    Object.freeze(value);
    for (const child of Object.values(value)) deepFreeze(child);
  }
  return value;
}

function integer(value, field, minimum, maximum) {
  if (!Number.isInteger(value)) throw new TypeError(`${field} must be an integer`);
  if (value < minimum || value > maximum) {
    throw new RangeError(`${field} must be between ${minimum} and ${maximum}`);
  }
  return value;
}

function inRange(value, criteria, prefix) {
  const minInclusive = criteria[`${prefix}MinInclusive`];
  const maxInclusive = criteria[`${prefix}MaxInclusive`];
  const minExclusive = criteria[`${prefix}MinExclusive`];
  const maxExclusive = criteria[`${prefix}MaxExclusive`];
  if (minInclusive != null && value < minInclusive) return false;
  if (maxInclusive != null && value > maxInclusive) return false;
  if (minExclusive != null && value <= minExclusive) return false;
  if (maxExclusive != null && value >= maxExclusive) return false;
  return true;
}

function bloodPressureMatches(criteria, systolic, diastolic) {
  const systolicMatches = inRange(systolic, criteria, 'sys');
  const diastolicMatches = inRange(diastolic, criteria, 'dia');
  return criteria.requireBothComponents
    ? systolicMatches && diastolicMatches
    : systolicMatches || diastolicMatches;
}

function matchesPopulation(rule, sex, ageYears) {
  if (rule.sex != null
      && rule.sex !== PhysiologicalSex.UNKNOWN
      && rule.sex !== sex
      && sex !== PhysiologicalSex.UNKNOWN) return false;
  if (rule.minAgeYears != null && ageYears < rule.minAgeYears) return false;
  if (rule.maxAgeYearsInclusive != null && ageYears > rule.maxAgeYearsInclusive) return false;
  return true;
}

function matchesValue(rule, value) {
  if (rule.minValueInclusive != null && value < rule.minValueInclusive) return false;
  if (rule.maxValueInclusive != null && value > rule.maxValueInclusive) return false;
  if (rule.minValueExclusive != null && value <= rule.minValueExclusive) return false;
  if (rule.maxValueExclusive != null && value >= rule.maxValueExclusive) return false;
  return true;
}

function rulesForMetric(metric, subtype = null) {
  return clinicalRuleSet.rules.filter((rule) => {
    if (rule.metric !== metric) return false;
    if (subtype == null) return rule.subtype == null;
    return rule.subtype == null || rule.subtype === subtype;
  });
}

function componentFact(component) {
  return {
    analyte: component.subtype,
    value: component.value,
    ruleId: component.rule.id,
    status: component.rule.status,
    actionLevel: component.rule.actionLevel,
    summaryKey: component.rule.summaryKey,
    recommendationPackageIds: component.rule.recommendationPackageIds,
    sourceIds: component.rule.sourceIds,
  };
}

function componentPriority(component) {
  return ACTION_PRIORITY[component.rule.actionLevel] * 10
    + STATUS_PRIORITY[component.rule.status];
}

export class DeterministicInterpretationEngine {
  constructor({ ruleSet = clinicalRuleSet } = {}) {
    this.ruleSet = ruleSet;
    Object.freeze(this);
  }

  evaluate({ context, measurement, ruleSetVersion = this.ruleSet.version }) {
    if (!context || typeof context !== 'object' || Array.isArray(context)) {
      throw new TypeError('context must be an object');
    }
    if (!measurement || typeof measurement !== 'object' || Array.isArray(measurement)) {
      throw new TypeError('measurement must be an object');
    }
    if (ruleSetVersion !== this.ruleSet.version) {
      throw new RangeError(`unsupported rule set ${ruleSetVersion}; loaded ${this.ruleSet.version}`);
    }
    requireEnum(context.metric, MetricType, 'metric');
    requireEnum(context.sex, PhysiologicalSex, 'physiologicalSex');
    if (context.sex === PhysiologicalSex.UNKNOWN) {
      throw new RangeError('physiological sex required for interpretation');
    }
    integer(context.ageYears, 'ageYears', 0, 130);
    this.#validateInput(context, measurement);

    switch (context.metric) {
      case MetricType.BLOOD_PRESSURE: return this.#evaluateBloodPressure(context, measurement);
      case MetricType.BMI: return this.#evaluateBmi(context, measurement);
      case MetricType.LIPIDS: return this.#evaluateLipids(context, measurement);
      case MetricType.URIC_ACID:
      case MetricType.GLUCOSE:
      case MetricType.HEMOGLOBIN:
        return this.#evaluateSingleValue(context, measurement);
      default:
        throw new RangeError('metric is unsupported');
    }
  }

  #validateInput(context, measurement) {
    const validator = new TechnicalValidator();
    let validation;
    switch (context.metric) {
      case MetricType.URIC_ACID:
      case MetricType.GLUCOSE:
      case MetricType.HEMOGLOBIN:
        validation = validator.validateSingleValue({
          metric: context.metric,
          canonicalValue: measurement.value1,
        });
        break;
      case MetricType.LIPIDS: {
        const validations = [validator.validateLipidMgDl(measurement.value1)];
        if (measurement.value2 != null) validations.push(validator.validateLipidMgDl(measurement.value2));
        if (measurement.value3 != null) validations.push(validator.validateLipidMgDl(measurement.value3));
        if (measurement.value4 != null) validations.push(validator.validateTriglyceridesMgDl(measurement.value4));
        validation = validations.find((item) => !item.isValid) ?? TechnicalValidationOk;
        break;
      }
      case MetricType.BLOOD_PRESSURE:
        if (measurement.value2 == null) throw new RangeError('diastolic required for blood pressure');
        validation = validator.validateBloodPressure(new BloodPressure({
          systolic: measurement.value1,
          diastolic: measurement.value2,
        }));
        break;
      case MetricType.BMI:
        if (measurement.value2 == null) throw new RangeError('weight required for BMI');
        validation = validator.validateBodyMass(new BodyMass({
          heightCm: measurement.value1,
          weightKg: measurement.value2,
        }));
        break;
    }
    if (!validation?.isValid) {
      throw new RangeError(`invalid canonical input: ${validation?.errorCode ?? 'validation.unknown'}`);
    }
  }

  #ageFallback(context) {
    const minimumByMetric = {
      [MetricType.URIC_ACID]: 1,
      [MetricType.GLUCOSE]: 18,
      [MetricType.BLOOD_PRESSURE]: 18,
      [MetricType.HEMOGLOBIN]: 5,
      [MetricType.LIPIDS]: 0,
      [MetricType.BMI]: 18,
    };
    const supportedMinimum = minimumByMetric[context.metric];
    const outOfSupportedAgeRange = context.ageYears < supportedMinimum;
    return {
      outOfSupportedAgeRange,
      fallbackNoteKey: outOfSupportedAgeRange ? 'disclaimer.age_fallback' : null,
      effectiveAgeYears: outOfSupportedAgeRange ? supportedMinimum : context.ageYears,
    };
  }

  #evaluateSingleValue(context, measurement) {
    const ageMeta = this.#ageFallback(context);
    const rules = rulesForMetric(context.metric, context.subtype ?? null)
      .filter((rule) => matchesPopulation(rule, context.sex, ageMeta.effectiveAgeYears))
      .sort((left, right) => right.priority - left.priority);
    const matched = rules.find((rule) => matchesValue(rule, measurement.value1));
    if (!matched) throw new RangeError(`no rule matched for ${context.metric} value=${measurement.value1}`);
    return this.#result({
      matched,
      context,
      measurement,
      ...ageMeta,
      extraFacts: context.subtype != null ? { subtype: context.subtype } : {},
    });
  }

  #evaluateBloodPressure(context, measurement) {
    const systolic = measurement.value1;
    const diastolic = measurement.value2;
    const ageMeta = this.#ageFallback(context);
    const candidates = rulesForMetric(MetricType.BLOOD_PRESSURE)
      .filter((rule) => rule.bloodPressure
        && bloodPressureMatches(rule.bloodPressure, systolic, diastolic))
      .map((rule) => ({ rule, severity: rule.bloodPressure.severity }))
      .sort((left, right) => right.severity - left.severity);
    if (candidates.length === 0) throw new RangeError(`no blood-pressure rule for ${systolic}/${diastolic}`);
    const matched = candidates[0].rule;
    return this.#result({
      matched,
      context,
      measurement,
      ...ageMeta,
      extraFacts: {
        systolic,
        diastolic,
        worstComponent: this.#bpWorstComponent(systolic, diastolic, matched.id),
      },
    });
  }

  #evaluateBmi(context, measurement) {
    const bodyMass = new BodyMass({ heightCm: measurement.value1, weightKg: measurement.value2 });
    const bmi = bodyMass.bmi;
    const ageMeta = this.#ageFallback(context);
    const matched = rulesForMetric(MetricType.BMI)
      .filter((rule) => matchesPopulation(rule, context.sex, ageMeta.effectiveAgeYears))
      .sort((left, right) => right.priority - left.priority)
      .find((rule) => matchesValue(rule, bmi));
    if (!matched) throw new RangeError(`no BMI rule for ${bmi}`);
    return this.#result({
      matched,
      context,
      measurement,
      ...ageMeta,
      extraFacts: { heightCm: bodyMass.heightCm, weightKg: bodyMass.weightKg, bmi },
      overrideValue: bmi,
    });
  }

  #evaluateLipidComponent(context, value, subtype, ageMeta) {
    const rule = rulesForMetric(MetricType.LIPIDS, subtype)
      .filter((candidate) => matchesPopulation(
        candidate,
        context.sex,
        ageMeta.effectiveAgeYears,
      ))
      .sort((left, right) => right.priority - left.priority)
      .find((candidate) => matchesValue(candidate, value));
    if (!rule) throw new RangeError(`no lipid rule for subtype=${subtype} value=${value}`);
    return { subtype, value, rule };
  }

  #evaluateLipids(context, measurement) {
    const total = measurement.value1;
    const ageMeta = this.#ageFallback(context);
    const subtype = context.subtype ?? LipidAnalyte.TOTAL;
    if (subtype !== LipidAnalyte.TOTAL) {
      const values = {
        [LipidAnalyte.LDL]: measurement.value2 ?? total,
        [LipidAnalyte.HDL]: measurement.value3 ?? total,
        [LipidAnalyte.TRIGLYCERIDES]: measurement.value4 ?? total,
      };
      const selectedValue = values[subtype] ?? total;
      const selected = this.#evaluateLipidComponent(context, selectedValue, subtype, ageMeta);
      return this.#result({
        matched: selected.rule,
        context,
        measurement,
        ...ageMeta,
        extraFacts: { analyte: subtype, components: [componentFact(selected)] },
        overrideValue: selectedValue,
      });
    }

    const components = [this.#evaluateLipidComponent(context, total, LipidAnalyte.TOTAL, ageMeta)];
    if (measurement.value2 != null) components.push(this.#evaluateLipidComponent(context, measurement.value2, LipidAnalyte.LDL, ageMeta));
    if (measurement.value3 != null) components.push(this.#evaluateLipidComponent(context, measurement.value3, LipidAnalyte.HDL, ageMeta));
    if (measurement.value4 != null) components.push(this.#evaluateLipidComponent(context, measurement.value4, LipidAnalyte.TRIGLYCERIDES, ageMeta));

    let overallAction = highestActionLevel(components.map((component) => component.rule.actionLevel));
    if (ageMeta.outOfSupportedAgeRange
        && ACTION_PRIORITY[overallAction] < ACTION_PRIORITY[ActionLevel.REPEAT_OR_CONFIRM]) {
      overallAction = ActionLevel.REPEAT_OR_CONFIRM;
    }
    const strongest = components.reduce((best, next) => (
      componentPriority(next) > componentPriority(best) ? next : best
    ));
    const recommendationPackageIds = [...new Set(components.flatMap(
      (component) => component.rule.recommendationPackageIds,
    ))];
    const sourceIds = [...new Set(components.flatMap((component) => component.rule.sourceIds))];
    const symptomContentIds = [...new Set(components.flatMap(
      (component) => component.rule.symptomContentIds,
    ))];
    return deepFreeze({
      ruleSetVersion: this.ruleSet.version,
      matchedRuleId: components[0].rule.id,
      status: strongest.rule.status,
      actionLevel: overallAction,
      summaryKey: strongest.rule.summaryKey,
      facts: {
        schemaVersion: AppVersions.factsSchema,
        metric: context.metric,
        ageYears: context.ageYears,
        sex: context.sex,
        value: total,
        ...(measurement.value2 != null ? { value2: measurement.value2 } : {}),
        ...(measurement.value3 != null ? { value3: measurement.value3 } : {}),
        ...(measurement.value4 != null ? { value4: measurement.value4 } : {}),
        analyte: LipidAnalyte.TOTAL,
        components: components.map(componentFact),
        overallComponent: strongest.subtype,
        reviewStatus: this.ruleSet.reviewStatus,
      },
      symptomContentIds,
      recommendationPackageIds,
      sourceIds,
      outOfSupportedAgeRange: ageMeta.outOfSupportedAgeRange,
      fallbackNoteKey: ageMeta.fallbackNoteKey,
    });
  }

  #result({ matched, context, measurement, outOfSupportedAgeRange, fallbackNoteKey, extraFacts, overrideValue }) {
    let actionLevel = matched.actionLevel;
    if (outOfSupportedAgeRange
        && ACTION_PRIORITY[actionLevel] < ACTION_PRIORITY[ActionLevel.REPEAT_OR_CONFIRM]) {
      actionLevel = ActionLevel.REPEAT_OR_CONFIRM;
    }
    return deepFreeze({
      ruleSetVersion: this.ruleSet.version,
      matchedRuleId: matched.id,
      status: matched.status,
      actionLevel,
      summaryKey: matched.summaryKey,
      facts: {
        schemaVersion: AppVersions.factsSchema,
        metric: context.metric,
        ageYears: context.ageYears,
        sex: context.sex,
        value: overrideValue ?? measurement.value1,
        ...(measurement.value2 != null ? { value2: measurement.value2 } : {}),
        reviewStatus: this.ruleSet.reviewStatus,
        ...extraFacts,
      },
      symptomContentIds: matched.symptomContentIds,
      recommendationPackageIds: matched.recommendationPackageIds,
      sourceIds: matched.sourceIds,
      outOfSupportedAgeRange,
      fallbackNoteKey,
    });
  }

  #bpWorstComponent(systolic, diastolic, ruleId) {
    if (ruleId === 'RULE-BP-LOW') {
      if (systolic < 90 && diastolic < 60) return 'both';
      return systolic < 90 ? 'systolic' : 'diastolic';
    }
    if (ruleId.startsWith('RULE-BP-HIGH') || ruleId === 'RULE-BP-CAUTION') {
      return this.#bpComponentSeverity(systolic, true)
        >= this.#bpComponentSeverity(diastolic, false) ? 'systolic' : 'diastolic';
    }
    return 'both';
  }

  #bpComponentSeverity(value, systolic) {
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
