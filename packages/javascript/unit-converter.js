import { MetricType, Unit, requireEnum } from './constants.js';
import { Quantity } from './models.js';

export const GLUCOSE_MMOL_TO_MG_DL = 18.0182;
export const URIC_UMOL_TO_MG_DL = 59.48;
export const CHOLESTEROL_MMOL_TO_MG_DL = 38.67;
export const TRIGLYCERIDES_MMOL_TO_MG_DL = 88.57;
export const HEMOGLOBIN_G_L_TO_G_DL = 10;

function quantity(value) {
  if (!(value instanceof Quantity)) throw new TypeError('input must be a Quantity');
  return value;
}

function requireUnit(input, expected) {
  if (input.unit !== expected) throw new RangeError(`expected unit ${expected}, got ${input.unit}`);
  return input;
}

export class UnitConverter {
  toCanonical(value, metric) {
    const input = quantity(value);
    requireEnum(metric, MetricType, 'metric');
    switch (metric) {
      case MetricType.URIC_ACID:
        if (input.unit === Unit.MG_DL) return input;
        if (input.unit === Unit.UMOL_L) return new Quantity(input.value / URIC_UMOL_TO_MG_DL, Unit.MG_DL);
        break;
      case MetricType.GLUCOSE:
        if (input.unit === Unit.MG_DL) return input;
        if (input.unit === Unit.MMOL_L) return new Quantity(input.value * GLUCOSE_MMOL_TO_MG_DL, Unit.MG_DL);
        break;
      case MetricType.HEMOGLOBIN:
        if (input.unit === Unit.G_DL) return input;
        if (input.unit === Unit.G_L) return new Quantity(input.value / HEMOGLOBIN_G_L_TO_G_DL, Unit.G_DL);
        break;
      case MetricType.LIPIDS:
        if (input.unit === Unit.MG_DL) return input;
        if (input.unit === Unit.MMOL_L) return new Quantity(input.value * CHOLESTEROL_MMOL_TO_MG_DL, Unit.MG_DL);
        break;
      case MetricType.BLOOD_PRESSURE: return requireUnit(input, Unit.MM_HG);
      case MetricType.BMI: return input;
    }
    throw new RangeError(`unsupported ${metric} unit: ${input.unit}`);
  }

  fromCanonical(value, target, metric) {
    const input = quantity(value);
    requireEnum(target, Unit, 'target');
    requireEnum(metric, MetricType, 'metric');
    switch (metric) {
      case MetricType.URIC_ACID:
        requireUnit(input, Unit.MG_DL);
        if (target === Unit.MG_DL) return input;
        if (target === Unit.UMOL_L) return new Quantity(input.value * URIC_UMOL_TO_MG_DL, Unit.UMOL_L);
        break;
      case MetricType.GLUCOSE:
        requireUnit(input, Unit.MG_DL);
        if (target === Unit.MG_DL) return input;
        if (target === Unit.MMOL_L) return new Quantity(input.value / GLUCOSE_MMOL_TO_MG_DL, Unit.MMOL_L);
        break;
      case MetricType.HEMOGLOBIN:
        requireUnit(input, Unit.G_DL);
        if (target === Unit.G_DL) return input;
        if (target === Unit.G_L) return new Quantity(input.value * HEMOGLOBIN_G_L_TO_G_DL, Unit.G_L);
        break;
      case MetricType.LIPIDS:
        requireUnit(input, Unit.MG_DL);
        if (target === Unit.MG_DL) return input;
        if (target === Unit.MMOL_L) return new Quantity(input.value / CHOLESTEROL_MMOL_TO_MG_DL, Unit.MMOL_L);
        break;
      case MetricType.BLOOD_PRESSURE: return requireUnit(input, Unit.MM_HG);
      case MetricType.BMI: return input;
    }
    throw new RangeError(`unsupported ${metric} target: ${target}`);
  }

  triglyceridesToCanonical(value) {
    const input = quantity(value);
    if (input.unit === Unit.MG_DL) return input;
    if (input.unit === Unit.MMOL_L) {
      return new Quantity(input.value * TRIGLYCERIDES_MMOL_TO_MG_DL, Unit.MG_DL);
    }
    throw new RangeError(`unsupported triglycerides unit: ${input.unit}`);
  }

  triglyceridesFromCanonical(value, target) {
    const input = requireUnit(quantity(value), Unit.MG_DL);
    if (target === Unit.MG_DL) return input;
    if (target === Unit.MMOL_L) {
      return new Quantity(input.value / TRIGLYCERIDES_MMOL_TO_MG_DL, Unit.MMOL_L);
    }
    throw new RangeError(`unsupported triglycerides target: ${target}`);
  }
}
