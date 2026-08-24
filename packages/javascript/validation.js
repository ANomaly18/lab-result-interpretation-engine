import { MetricType } from './constants.js';
import { BloodPressure, BodyMass } from './models.js';

function result(isValid, errorCode = null, requiresExtremeConfirm = false) {
  return Object.freeze({ isValid, errorCode, requiresExtremeConfirm });
}

function invalid(code) {
  return result(false, code);
}

function extreme(code) {
  return result(true, code, true);
}

function notFinite(value) {
  return typeof value !== 'number' || !Number.isFinite(value);
}

export const TechnicalValidationOk = result(true);

export class TechnicalValidator {
  validateHeightCm(cm) {
    if (notFinite(cm)) return invalid('validation.not_finite');
    if (cm < 40 || cm > 250) return invalid('validation.height_out_of_range');
    return TechnicalValidationOk;
  }

  validateWeightKg(kg) {
    if (notFinite(kg)) return invalid('validation.not_finite');
    if (kg < 2 || kg > 400) return invalid('validation.weight_out_of_range');
    return TechnicalValidationOk;
  }

  validateUricMgDl(value) {
    if (notFinite(value)) return invalid('validation.not_finite');
    if (value < 0.1 || value > 30) return invalid('validation.uric_out_of_range');
    return TechnicalValidationOk;
  }

  validateGlucoseMgDl(value) {
    if (notFinite(value)) return invalid('validation.not_finite');
    if (value < 10 || value > 1000) return invalid('validation.glucose_out_of_range');
    if (value < 40 || value > 400) return extreme('validation.glucose_extreme');
    return TechnicalValidationOk;
  }

  validateHemoglobinGdl(value) {
    if (notFinite(value)) return invalid('validation.not_finite');
    if (value < 1 || value > 25) return invalid('validation.hb_out_of_range');
    if (value < 5 || value > 20) return extreme('validation.hb_extreme');
    return TechnicalValidationOk;
  }

  validateLipidMgDl(value) {
    if (notFinite(value)) return invalid('validation.not_finite');
    if (value < 1 || value > 1000) return invalid('validation.lipid_out_of_range');
    return TechnicalValidationOk;
  }

  validateTriglyceridesMgDl(value) {
    if (notFinite(value)) return invalid('validation.not_finite');
    if (value < 1 || value > 5000) return invalid('validation.tg_out_of_range');
    return TechnicalValidationOk;
  }

  validateBloodPressure(value) {
    const bp = value instanceof BloodPressure ? value : new BloodPressure(value);
    if (bp.systolic < 50 || bp.systolic > 300) return invalid('validation.systolic_out_of_range');
    if (bp.diastolic < 30 || bp.diastolic > 200) return invalid('validation.diastolic_out_of_range');
    if (!bp.isValidShape) return invalid('validation.bp_systolic_must_exceed_diastolic');
    return TechnicalValidationOk;
  }

  validateBodyMass(value) {
    const bodyMass = value instanceof BodyMass ? value : new BodyMass(value);
    const height = this.validateHeightCm(bodyMass.heightCm);
    return height.isValid ? this.validateWeightKg(bodyMass.weightKg) : height;
  }

  validateSingleValue({ metric, canonicalValue }) {
    switch (metric) {
      case MetricType.URIC_ACID: return this.validateUricMgDl(canonicalValue);
      case MetricType.GLUCOSE: return this.validateGlucoseMgDl(canonicalValue);
      case MetricType.HEMOGLOBIN: return this.validateHemoglobinGdl(canonicalValue);
      case MetricType.LIPIDS: return this.validateLipidMgDl(canonicalValue);
      case MetricType.BLOOD_PRESSURE:
      case MetricType.BMI:
        return invalid('validation.use_typed_validator');
      default:
        return invalid('validation.metric_unsupported');
    }
  }
}
