import { Unit, requireEnum } from './constants.js';

function finiteNumber(value, field) {
  if (typeof value !== 'number' || !Number.isFinite(value)) {
    throw new TypeError(`${field} must be a finite number`);
  }
  return value;
}

export class Quantity {
  constructor(value, unit) {
    this.value = finiteNumber(value, 'value');
    this.unit = requireEnum(unit, Unit, 'unit');
    Object.freeze(this);
  }

  copyWith({ value = this.value, unit = this.unit } = {}) {
    return new Quantity(value, unit);
  }
}

export class BloodPressure {
  constructor({ systolic, diastolic }) {
    this.systolic = finiteNumber(systolic, 'systolic');
    this.diastolic = finiteNumber(diastolic, 'diastolic');
    Object.freeze(this);
  }

  get isValidShape() {
    return this.systolic > this.diastolic;
  }
}

export class BodyMass {
  constructor({ heightCm, weightKg }) {
    this.heightCm = finiteNumber(heightCm, 'heightCm');
    this.weightKg = finiteNumber(weightKg, 'weightKg');
    Object.freeze(this);
  }

  get bmi() {
    const meters = this.heightCm / 100;
    if (meters <= 0) throw new RangeError('height must be positive');
    return this.weightKg / (meters * meters);
  }
}
