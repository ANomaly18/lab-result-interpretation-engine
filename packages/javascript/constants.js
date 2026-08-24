export const MetricType = Object.freeze({
  URIC_ACID: 'uricAcid',
  GLUCOSE: 'glucose',
  HEMOGLOBIN: 'hemoglobin',
  LIPIDS: 'lipids',
  BLOOD_PRESSURE: 'bloodPressure',
  BMI: 'bmi',
});

export const GlucoseSubtype = Object.freeze({
  FASTING: 'fasting',
  RANDOM: 'random',
  TWO_HOUR_POST_MEAL: 'twoHourPostMeal',
});

export const LipidAnalyte = Object.freeze({
  TOTAL: 'total',
  LDL: 'ldl',
  HDL: 'hdl',
  TRIGLYCERIDES: 'triglycerides',
});

export const PhysiologicalSex = Object.freeze({
  MALE: 'male',
  FEMALE: 'female',
  UNKNOWN: 'unknown',
});

export const InterpretationStatus = Object.freeze({
  VERY_LOW: 'veryLow',
  LOW: 'low',
  NORMAL: 'normal',
  CAUTION: 'caution',
  HIGH: 'high',
});

export const ActionLevel = Object.freeze({
  SELF_CARE: 'selfCare',
  REPEAT_OR_CONFIRM: 'repeatOrConfirm',
  CLINICAL_REVIEW: 'clinicalReview',
  URGENT_CARE: 'urgentCare',
});

export const RecommendationGroup = Object.freeze({
  PREFER: 'prefer',
  LIMIT: 'limit',
  AVOID: 'avoid',
  SAFETY: 'safety',
});

export const Unit = Object.freeze({
  MG_DL: 'mgDl',
  MMOL_L: 'mmolL',
  UMOL_L: 'umolL',
  G_DL: 'gDl',
  G_L: 'gL',
  MM_HG: 'mmHg',
  CM: 'cm',
  KG: 'kg',
  KG_PER_M2: 'kgPerM2',
});

export const ACTION_PRIORITY = Object.freeze({
  [ActionLevel.SELF_CARE]: 1,
  [ActionLevel.REPEAT_OR_CONFIRM]: 2,
  [ActionLevel.CLINICAL_REVIEW]: 3,
  [ActionLevel.URGENT_CARE]: 4,
});

export function requireEnum(value, values, field) {
  if (!Object.values(values).includes(value)) {
    throw new RangeError(`${field} is unsupported`);
  }
  return value;
}

export function highestActionLevel(levels) {
  let highest = ActionLevel.SELF_CARE;
  for (const level of levels) {
    requireEnum(level, ActionLevel, 'actionLevel');
    if (ACTION_PRIORITY[level] > ACTION_PRIORITY[highest]) highest = level;
  }
  return highest;
}
