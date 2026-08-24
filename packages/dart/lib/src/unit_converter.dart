import 'metric_type.dart';
import 'units.dart';

/// Converts display units to canonical units and back.
/// Does not classify clinical status.
class UnitConverter {
  const UnitConverter();

  static const glucoseMmolToMgDl = 18.0182;
  static const uricUmolToMgDl = 59.48;
  static const cholesterolMmolToMgDl = 38.67;
  static const triglyceridesMmolToMgDl = 88.57;
  static const hemoglobinGlToGdl = 10.0;

  Quantity toCanonical(Quantity input, MetricType metric) {
    _requireFinite(input);
    return switch (metric) {
      MetricType.uricAcid => _toUricCanonical(input),
      MetricType.glucose => _toGlucoseCanonical(input),
      MetricType.hemoglobin => _toHbCanonical(input),
      MetricType.lipids => _toLipidCanonical(input),
      MetricType.bloodPressure => _requireUnit(input, Unit.mmHg),
      MetricType.bmi => input,
    };
  }

  Quantity fromCanonical(Quantity canonical, Unit target, MetricType metric) {
    _requireFinite(canonical);
    return switch (metric) {
      MetricType.uricAcid => _fromUricCanonical(canonical, target),
      MetricType.glucose => _fromGlucoseCanonical(canonical, target),
      MetricType.hemoglobin => _fromHbCanonical(canonical, target),
      MetricType.lipids => _fromLipidCanonical(canonical, target),
      MetricType.bloodPressure => _requireUnit(canonical, Unit.mmHg),
      MetricType.bmi => canonical,
    };
  }

  Quantity _toUricCanonical(Quantity input) {
    return switch (input.unit) {
      Unit.mgDl => input,
      Unit.umolL => Quantity(input.value / uricUmolToMgDl, Unit.mgDl),
      _ => throw ArgumentError('unsupported uric unit: ${input.unit}'),
    };
  }

  Quantity _fromUricCanonical(Quantity canonical, Unit target) {
    _requireUnit(canonical, Unit.mgDl);
    return switch (target) {
      Unit.mgDl => canonical,
      Unit.umolL => Quantity(canonical.value * uricUmolToMgDl, Unit.umolL),
      _ => throw ArgumentError('unsupported uric target: $target'),
    };
  }

  Quantity _toGlucoseCanonical(Quantity input) {
    return switch (input.unit) {
      Unit.mgDl => input,
      Unit.mmolL => Quantity(input.value * glucoseMmolToMgDl, Unit.mgDl),
      _ => throw ArgumentError('unsupported glucose unit: ${input.unit}'),
    };
  }

  Quantity _fromGlucoseCanonical(Quantity canonical, Unit target) {
    _requireUnit(canonical, Unit.mgDl);
    return switch (target) {
      Unit.mgDl => canonical,
      Unit.mmolL => Quantity(canonical.value / glucoseMmolToMgDl, Unit.mmolL),
      _ => throw ArgumentError('unsupported glucose target: $target'),
    };
  }

  Quantity _toHbCanonical(Quantity input) {
    return switch (input.unit) {
      Unit.gDl => input,
      Unit.gL => Quantity(input.value / hemoglobinGlToGdl, Unit.gDl),
      _ => throw ArgumentError('unsupported hemoglobin unit: ${input.unit}'),
    };
  }

  Quantity _fromHbCanonical(Quantity canonical, Unit target) {
    _requireUnit(canonical, Unit.gDl);
    return switch (target) {
      Unit.gDl => canonical,
      Unit.gL => Quantity(canonical.value * hemoglobinGlToGdl, Unit.gL),
      _ => throw ArgumentError('unsupported hemoglobin target: $target'),
    };
  }

  Quantity _toLipidCanonical(Quantity input) {
    // Total/LDL/HDL use cholesterol factor; TG uses dedicated factor.
    // Caller supplies analyte context via unit choice only for mg/dL or mmol/L.
    return switch (input.unit) {
      Unit.mgDl => input,
      Unit.mmolL => Quantity(input.value * cholesterolMmolToMgDl, Unit.mgDl),
      _ => throw ArgumentError('unsupported lipid unit: ${input.unit}'),
    };
  }

  Quantity triglyceridesToCanonical(Quantity input) {
    _requireFinite(input);
    return switch (input.unit) {
      Unit.mgDl => input,
      Unit.mmolL => Quantity(input.value * triglyceridesMmolToMgDl, Unit.mgDl),
      _ => throw ArgumentError('unsupported TG unit: ${input.unit}'),
    };
  }

  Quantity triglyceridesFromCanonical(Quantity canonical, Unit target) {
    _requireFinite(canonical);
    _requireUnit(canonical, Unit.mgDl);
    return switch (target) {
      Unit.mgDl => canonical,
      Unit.mmolL => Quantity(
        canonical.value / triglyceridesMmolToMgDl,
        Unit.mmolL,
      ),
      _ => throw ArgumentError('unsupported TG target: $target'),
    };
  }

  Quantity _fromLipidCanonical(Quantity canonical, Unit target) {
    _requireUnit(canonical, Unit.mgDl);
    return switch (target) {
      Unit.mgDl => canonical,
      Unit.mmolL => Quantity(
        canonical.value / cholesterolMmolToMgDl,
        Unit.mmolL,
      ),
      _ => throw ArgumentError('unsupported lipid target: $target'),
    };
  }

  Quantity _requireUnit(Quantity input, Unit expected) {
    if (input.unit != expected) {
      throw ArgumentError('expected unit $expected, got ${input.unit}');
    }
    return input;
  }

  void _requireFinite(Quantity input) {
    if (!input.value.isFinite) {
      throw ArgumentError.value(input.value, 'quantity', 'must be finite');
    }
  }
}
