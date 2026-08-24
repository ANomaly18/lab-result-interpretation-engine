import {
  ACTION_PRIORITY,
  ActionLevel,
  InterpretationStatus,
  RecommendationGroup,
  highestActionLevel,
  requireEnum,
} from './constants.js';
import {
  nutritionObjects,
  recommendationData,
  recommendationItems,
  recommendationObjectAdvices,
  recommendationPackages,
} from './data-access.js';

const CONFLICT_RANK = Object.freeze({
  [RecommendationGroup.PREFER]: 1,
  [RecommendationGroup.LIMIT]: 2,
  [RecommendationGroup.AVOID]: 3,
  [RecommendationGroup.SAFETY]: 4,
});

const DISPLAY_RANK = Object.freeze({
  [RecommendationGroup.SAFETY]: 0,
  [RecommendationGroup.PREFER]: 1,
  [RecommendationGroup.LIMIT]: 2,
  [RecommendationGroup.AVOID]: 3,
});

function itemWins(candidate, current) {
  const groupDifference = CONFLICT_RANK[candidate.group] - CONFLICT_RANK[current.group];
  return groupDifference !== 0 ? groupDifference > 0 : candidate.priority > current.priority;
}

function resolveItemConflicts(items) {
  const resolved = new Map();
  for (const item of items) {
    const identity = item.conflictKey ?? item.key;
    const current = resolved.get(identity);
    if (!current || itemWins(item, current)) resolved.set(identity, item);
  }
  return [...resolved.values()];
}

function objectAdviceWins(candidate, current) {
  const groupDifference = CONFLICT_RANK[candidate.group] - CONFLICT_RANK[current.group];
  return groupDifference !== 0 ? groupDifference > 0 : candidate.priority > current.priority;
}

export function resolveObjectAdvices(packageIds, { resolveConflicts = false } = {}) {
  if (!Array.isArray(packageIds)) throw new TypeError('packageIds must be an array');
  const resolved = new Map();
  for (const packageId of packageIds) {
    const keys = recommendationData.packageAdviceKeys[packageId] ?? [];
    for (const key of keys) {
      const advice = recommendationObjectAdvices[key];
      if (!advice) continue;
      const identity = resolveConflicts
        ? advice.conflictKey ?? advice.objectId
        : `${advice.objectId}|${advice.group}`;
      const current = resolved.get(identity);
      if (!current || (resolveConflicts
        ? objectAdviceWins(advice, current)
        : advice.priority > current.priority)) {
        resolved.set(identity, advice);
      }
    }
  }
  return [...resolved.values()];
}

function sourceIds(items, objectAdvices = []) {
  return [...new Set([
    ...items.flatMap((item) => item.sourceIds),
    ...objectAdvices.flatMap((advice) => advice.sourceIds),
  ])];
}

function displaySort(left, right) {
  const rank = DISPLAY_RANK[left.group] - DISPLAY_RANK[right.group];
  return rank !== 0 ? rank : right.priority - left.priority;
}

function limitForDashboard(items) {
  return [
    ...items.filter((item) => item.group === RecommendationGroup.SAFETY),
    ...items.filter((item) => item.group === RecommendationGroup.PREFER).slice(0, 3),
    ...items.filter((item) => item.group === RecommendationGroup.LIMIT).slice(0, 3),
    ...items.filter((item) => item.group === RecommendationGroup.AVOID).slice(0, 2),
  ];
}

export class UnifiedRecommendation {
  constructor({
    items,
    objectAdvices = [],
    disclaimers,
    sourceIds: sourceIdValues,
    highestActionLevel: highest,
    contentPackVersion,
    isUrgentSafetyMode = false,
  }) {
    this.items = Object.freeze([...items]);
    this.objectAdvices = Object.freeze([...objectAdvices]);
    this.disclaimers = Object.freeze([...disclaimers]);
    this.sourceIds = Object.freeze([...sourceIdValues]);
    this.highestActionLevel = highest;
    this.contentPackVersion = contentPackVersion;
    this.isUrgentSafetyMode = isUrgentSafetyMode;
    Object.freeze(this);
  }

  ofGroup(group) {
    requireEnum(group, RecommendationGroup, 'group');
    return this.items.filter((item) => item.group === group);
  }

  objectOfGroup(group) {
    requireEnum(group, RecommendationGroup, 'group');
    return this.objectAdvices.filter((item) => item.group === group);
  }

  toJSON({ dashboardLimit = false } = {}) {
    const items = dashboardLimit ? limitForDashboard(this.items) : this.items;
    return {
      schemaVersion: 2,
      contentPackVersion: this.contentPackVersion,
      engine: 'recommendation-2026.2',
      highestActionLevel: this.highestActionLevel,
      isUrgentSafetyMode: this.isUrgentSafetyMode,
      disclaimers: this.disclaimers,
      sourceIds: this.sourceIds,
      items,
      objectAdvices: this.objectAdvices,
    };
  }
}

function ensureKeys(current, keys) {
  const values = new Map(current.map((item) => [item.key, item]));
  for (const key of keys) {
    const item = recommendationItems[key];
    if (item) values.set(key, item);
  }
  return [...values.values()];
}

function validateInput(input) {
  if (!input || typeof input !== 'object' || Array.isArray(input)) {
    throw new TypeError('recommendation input must be an object');
  }
  if (!Array.isArray(input.packageIds) || input.packageIds.some((id) => typeof id !== 'string')) {
    throw new TypeError('packageIds must be an array of strings');
  }
  requireEnum(input.actionLevel, ActionLevel, 'actionLevel');
  requireEnum(input.status, InterpretationStatus, 'status');
  if (typeof input.metric !== 'string' || !input.metric) throw new TypeError('metric must be a string');
  if (input.outOfSupportedAgeRange != null && typeof input.outOfSupportedAgeRange !== 'boolean') {
    throw new TypeError('outOfSupportedAgeRange must be a boolean');
  }
  return { ...input, outOfSupportedAgeRange: input.outOfSupportedAgeRange ?? false };
}

export class DefaultRecommendationResolver {
  constructor({ packages = recommendationPackages } = {}) {
    this.packages = packages;
    Object.freeze(this);
  }

  resolvePackage(packageId) {
    const value = this.packages[packageId];
    if (!value) throw new RangeError(`unknown package: ${packageId}`);
    return value;
  }

  resolvePackages(packageIds, {
    actionLevel = ActionLevel.SELF_CARE,
    status = InterpretationStatus.NORMAL,
    outOfSupportedAgeRange = false,
    metric = 'unknown',
    dashboardLimit = false,
  } = {}) {
    return this.aggregate([{
      packageIds,
      actionLevel,
      status,
      metric,
      outOfSupportedAgeRange,
    }], { dashboardLimit });
  }

  aggregate(latest, { dashboardLimit = false } = {}) {
    if (!Array.isArray(latest)) throw new TypeError('latest must be an array');
    const disclaimerKeys = recommendationData.disclaimerKeys;
    if (latest.length === 0) {
      const base = this.resolvePackage('NUT-BASE-HEALTHY');
      const objectAdvices = resolveObjectAdvices(['NUT-BASE-HEALTHY']);
      return new UnifiedRecommendation({
        items: base.items,
        objectAdvices,
        disclaimers: [disclaimerKeys.general],
        sourceIds: sourceIds(base.items, objectAdvices),
        highestActionLevel: ActionLevel.SELF_CARE,
        contentPackVersion: recommendationData.contentPackVersion,
      });
    }

    const ordered = latest.map(validateInput)
      .sort((left, right) => ACTION_PRIORITY[right.actionLevel] - ACTION_PRIORITY[left.actionLevel]);
    const resolveConflicts = ordered.length > 1;
    const highest = highestActionLevel(ordered.map((input) => input.actionLevel));
    const urgent = highest === ActionLevel.URGENT_CARE;
    const ageFallback = ordered.some((input) => input.outOfSupportedAgeRange);
    const hasUaHigh = ordered.some((input) => input.metric === 'uricAcid'
      && input.status === InterpretationStatus.HIGH);
    const hasHbLow = ordered.some((input) => input.metric === 'hemoglobin'
      && [InterpretationStatus.LOW, InterpretationStatus.VERY_LOW, InterpretationStatus.CAUTION]
        .includes(input.status));
    const hasBmiLow = ordered.some((input) => input.metric === 'bmi'
      && input.status === InterpretationStatus.LOW);
    const hasGlucoseOrLipidHigh = ordered.some((input) => (
      input.metric === 'glucose' || input.metric === 'lipids'
    ) && [InterpretationStatus.HIGH, InterpretationStatus.CAUTION].includes(input.status));
    const hasBpHigh = ordered.some((input) => input.metric === 'bloodPressure'
      && [InterpretationStatus.HIGH, InterpretationStatus.CAUTION].includes(input.status));
    const hasBpLow = ordered.some((input) => input.metric === 'bloodPressure'
      && input.status === InterpretationStatus.LOW);

    const collected = new Map();
    const disclaimers = new Set([disclaimerKeys.general]);
    for (const input of ordered) {
      for (const packageId of input.packageIds) {
        const recommendationPackage = this.resolvePackage(packageId);
        for (const disclaimer of recommendationPackage.disclaimers) disclaimers.add(disclaimer);
        for (const item of recommendationPackage.items) {
          const identity = resolveConflicts ? item.conflictKey ?? item.key : item.key;
          const current = collected.get(identity);
          if (!current || (resolveConflicts
            ? itemWins(item, current)
            : item.priority > current.priority)) collected.set(identity, item);
        }
      }
    }

    let items = [...collected.values()];
    let objectAdvices = resolveObjectAdvices(
      ordered.flatMap((input) => input.packageIds),
      { resolveConflicts },
    );

    if (hasHbLow && hasUaHigh) {
      items = items.filter((item) => item.key !== 'nut.core.limit.red-meat');
      items = ensureKeys(items, [
        'nut.core.prefer.fish-poultry',
        'nut.core.prefer.plant-protein',
        'nut.core.prefer.vitamin-c-foods',
        'nut.core.avoid.offal',
      ]);
      disclaimers.add(disclaimerKeys.ironCause);
      objectAdvices = objectAdvices.filter((advice) => advice.key !== 'obj.ua.high.beef');
    }

    if (hasBpHigh) {
      items = ensureKeys(items, ['nut.core.avoid.potassium-salt-auto']);
      disclaimers.add(disclaimerKeys.kidneyCaution);
    }

    if (hasBpLow) {
      items = items.filter((item) => !item.tags.includes('add-salt'));
      items = ensureKeys(items, ['nut.core.avoid.add-salt-for-low-bp']);
      objectAdvices = objectAdvices.filter((advice) => advice.objectId !== 'product.potassium-salt');
    }

    const hasAcuteGlucose = ordered.some((input) => input.metric === 'glucose'
      && [InterpretationStatus.LOW, InterpretationStatus.VERY_LOW].includes(input.status));
    if (hasAcuteGlucose || urgent) {
      const safety = items.filter((item) => item.group === RecommendationGroup.SAFETY);
      const support = items.filter((item) => item.group !== RecommendationGroup.SAFETY
        && !item.tags.includes('added-sugar')
        && item.key !== 'nut.core.avoid.daily-ssb')
        .sort((left, right) => right.priority - left.priority);
      items = [...safety, ...support.slice(0, 2)];
      objectAdvices = objectAdvices.filter((advice) => advice.key.startsWith('obj.glu.low.'));
      disclaimers.add(disclaimerKeys.urgent);
    }

    if (hasBmiLow && hasGlucoseOrLipidHigh) {
      items = items.filter((item) => item.key !== 'nut.core.avoid.daily-ssb'
        || hasGlucoseOrLipidHigh);
      items = ensureKeys(items, [
        'nut.core.prefer.regular-meals',
        'nut.core.prefer.lean-protein',
        'nut.core.prefer.whole-grains',
        'nut.core.limit.sugary-drinks',
      ]);
      objectAdvices = objectAdvices.filter((advice) => advice.objectId !== 'drink.soda'
        && advice.objectId !== 'food.fried-food');
    }

    if (ageFallback) {
      items = items.filter((item) => item.key !== 'nut.core.avoid.crash-diet'
        || item.group === RecommendationGroup.AVOID);
      if (ordered.some((input) => input.metric === 'bmi' && input.outOfSupportedAgeRange)) {
        items = items.filter((item) => item.key !== 'nut.core.avoid.crash-diet');
        items = ensureKeys(items, ['nut.core.avoid.crash-diet']);
      }
      disclaimers.add(disclaimerKeys.ageFallback);
    }

    items = items.filter((item) => !item.tags.includes('potassium-target')
      && !item.tags.includes('iron-supplement-dose')
      && !item.tags.includes('crash-calorie-target'));
    objectAdvices = objectAdvices.filter((advice) => !advice.safetyFlags.includes('supplement-dose')
      && advice.sourceIds.length > 0);
    if (resolveConflicts) items = resolveItemConflicts(items);
    items.sort(displaySort);
    objectAdvices.sort(displaySort);
    if (dashboardLimit) items = limitForDashboard(items);

    return new UnifiedRecommendation({
      items,
      objectAdvices,
      disclaimers: [...disclaimers],
      sourceIds: sourceIds(items, objectAdvices),
      highestActionLevel: highest,
      contentPackVersion: recommendationData.contentPackVersion,
      isUrgentSafetyMode: urgent || hasAcuteGlucose,
    });
  }
}

export const NutritionCatalog = Object.freeze({
  contentPackVersion: recommendationData.contentPackVersion,
  items: recommendationItems,
  packages: recommendationPackages,
});

export const NutritionObjectCatalog = Object.freeze({
  objects: nutritionObjects,
  advices: recommendationObjectAdvices,
  forPackages: resolveObjectAdvices,
});
