import 'blood_pressure.dart';
import 'body_mass.dart';
import 'metric_type.dart';

class TechnicalValidationResult {
  const TechnicalValidationResult({
    required this.isValid,
    this.errorCode,
    this.requiresExtremeConfirm = false,
  });

  final bool isValid;
  final String? errorCode;
  final bool requiresExtremeConfirm;

  static const ok = TechnicalValidationResult(isValid: true);

  factory TechnicalValidationResult.invalid(String code) {
    return TechnicalValidationResult(isValid: false, errorCode: code);
  }

  factory TechnicalValidationResult.extreme(String code) {
    return TechnicalValidationResult(
      isValid: true,
      errorCode: code,
      requiresExtremeConfirm: true,
    );
  }
}

/// Technical ranges from FR-VAL-001. Not clinical classification.
class TechnicalValidator {
  const TechnicalValidator();

  TechnicalValidationResult validateHeightCm(double cm) {
    if (!cm.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (cm < 40 || cm > 250) {
      return TechnicalValidationResult.invalid(
        'validation.height_out_of_range',
      );
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateWeightKg(double kg) {
    if (!kg.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (kg < 2 || kg > 400) {
      return TechnicalValidationResult.invalid(
        'validation.weight_out_of_range',
      );
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateUricMgDl(double value) {
    if (!value.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (value < 0.1 || value > 30) {
      return TechnicalValidationResult.invalid('validation.uric_out_of_range');
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateGlucoseMgDl(double value) {
    if (!value.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (value < 10 || value > 1000) {
      return TechnicalValidationResult.invalid(
        'validation.glucose_out_of_range',
      );
    }
    if (value < 40 || value > 400) {
      return TechnicalValidationResult.extreme('validation.glucose_extreme');
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateHemoglobinGdl(double value) {
    if (!value.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (value < 1 || value > 25) {
      return TechnicalValidationResult.invalid('validation.hb_out_of_range');
    }
    if (value < 5 || value > 20) {
      return TechnicalValidationResult.extreme('validation.hb_extreme');
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateLipidMgDl(double value) {
    if (!value.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (value < 1 || value > 1000) {
      return TechnicalValidationResult.invalid('validation.lipid_out_of_range');
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateTriglyceridesMgDl(double value) {
    if (!value.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (value < 1 || value > 5000) {
      return TechnicalValidationResult.invalid('validation.tg_out_of_range');
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateBloodPressure(BloodPressure bp) {
    if (!bp.systolic.isFinite || !bp.diastolic.isFinite) {
      return TechnicalValidationResult.invalid('validation.not_finite');
    }
    if (bp.systolic < 50 || bp.systolic > 300) {
      return TechnicalValidationResult.invalid(
        'validation.systolic_out_of_range',
      );
    }
    if (bp.diastolic < 30 || bp.diastolic > 200) {
      return TechnicalValidationResult.invalid(
        'validation.diastolic_out_of_range',
      );
    }
    if (!bp.isValidShape) {
      return TechnicalValidationResult.invalid(
        'validation.bp_systolic_must_exceed_diastolic',
      );
    }
    return TechnicalValidationResult.ok;
  }

  TechnicalValidationResult validateBodyMass(BodyMass bodyMass) {
    final height = validateHeightCm(bodyMass.heightCm);
    if (!height.isValid) return height;
    return validateWeightKg(bodyMass.weightKg);
  }

  TechnicalValidationResult validateSingleValue({
    required MetricType metric,
    required double canonicalValue,
  }) {
    return switch (metric) {
      MetricType.uricAcid => validateUricMgDl(canonicalValue),
      MetricType.glucose => validateGlucoseMgDl(canonicalValue),
      MetricType.hemoglobin => validateHemoglobinGdl(canonicalValue),
      MetricType.lipids => validateLipidMgDl(canonicalValue),
      MetricType.bloodPressure || MetricType.bmi =>
        TechnicalValidationResult.invalid('validation.use_typed_validator'),
    };
  }
}
