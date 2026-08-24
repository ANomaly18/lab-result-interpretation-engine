import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import {
  ActionLevel,
  DefaultRecommendationResolver,
  DeterministicInterpretationEngine,
  InterpretationStatus,
  MetricType,
  PhysiologicalSex,
  Quantity,
  RecommendationGroup,
  Unit,
  UnitConverter,
  clinicalRuleSet,
  nutritionObjects,
  recommendationPackages,
} from './index.js';

test('matches all shared cross-runtime interpretation cases', async () => {
  const fixtures = JSON.parse(await readFile(
    new URL('../../fixtures/interpretation-cases.json', import.meta.url),
    'utf8',
  ));
  const engine = new DeterministicInterpretationEngine();
  const resolver = new DefaultRecommendationResolver();
  for (const fixture of fixtures) {
    const result = engine.evaluate({ context: fixture.context, measurement: fixture.measurement });
    const expected = fixture.expected;
    assert.equal(result.matchedRuleId, expected.matchedRuleId, fixture.id);
    assert.equal(result.status, expected.status, fixture.id);
    assert.equal(result.actionLevel, expected.actionLevel, fixture.id);
    assert.equal(result.summaryKey, expected.summaryKey, fixture.id);
    assert.deepEqual(result.recommendationPackageIds, expected.recommendationPackageIds, fixture.id);
    assert.deepEqual(result.sourceIds, expected.sourceIds, fixture.id);
    assert.equal(result.outOfSupportedAgeRange, expected.outOfSupportedAgeRange, fixture.id);
    assert.equal(result.fallbackNoteKey, expected.fallbackNoteKey, fixture.id);
    assert.deepEqual(result.facts, expected.facts, fixture.id);

    const guidance = resolver.resolvePackages(result.recommendationPackageIds, {
      actionLevel: result.actionLevel,
      status: result.status,
      outOfSupportedAgeRange: result.outOfSupportedAgeRange,
      metric: fixture.context.metric,
    });
    assert.equal(guidance.highestActionLevel, expected.guidance.highestActionLevel, fixture.id);
    assert.equal(guidance.isUrgentSafetyMode, expected.guidance.isUrgentSafetyMode, fixture.id);
    assert.deepEqual(guidance.items.map((item) => item.key), expected.guidance.itemKeys, fixture.id);
    assert.deepEqual(
      guidance.objectAdvices.map((item) => item.key),
      expected.guidance.objectAdviceKeys,
      fixture.id,
    );
    assert.deepEqual(guidance.disclaimers, expected.guidance.disclaimers, fixture.id);
  }
});

test('exports the complete rules, packages, and described object catalog', async () => {
  assert.ok(clinicalRuleSet.rules.length > 50);
  assert.equal(Object.keys(recommendationPackages).length, 23);
  assert.equal(Object.keys(nutritionObjects).length, 103);
  const manifest = JSON.parse(await readFile(
    new URL('../../assets/recommendations/manifest.json', import.meta.url),
    'utf8',
  ));
  assert.equal(manifest.assets.length, 103);
  for (const asset of manifest.assets) {
    const object = nutritionObjects[asset.objectId];
    assert.ok(object, asset.objectId);
    assert.equal(object.imageAsset, asset.path, asset.objectId);
    assert.ok(object.nameId && object.nameEn && object.descriptionId && object.descriptionEn, asset.objectId);
  }
});

test('unit conversions preserve the Dart canonical factors', () => {
  const converter = new UnitConverter();
  const glucose = converter.toCanonical(new Quantity(5.5, Unit.MMOL_L), MetricType.GLUCOSE);
  assert.ok(Math.abs(glucose.value - 99.1001) < 1e-9);
  assert.equal(glucose.unit, Unit.MG_DL);
  const roundTrip = converter.fromCanonical(glucose, Unit.MMOL_L, MetricType.GLUCOSE);
  assert.ok(Math.abs(roundTrip.value - 5.5) < 1e-12);
});

test('fails closed for unknown sex, missing components, and invalid ranges', () => {
  const engine = new DeterministicInterpretationEngine();
  assert.throws(() => engine.evaluate({
    context: { metric: MetricType.GLUCOSE, subtype: 'fasting', sex: PhysiologicalSex.UNKNOWN, ageYears: 30, interpretedAtMs: 0 },
    measurement: { value1: 100 },
  }), /sex required/);
  assert.throws(() => engine.evaluate({
    context: { metric: MetricType.BLOOD_PRESSURE, sex: PhysiologicalSex.MALE, ageYears: 30, interpretedAtMs: 0 },
    measurement: { value1: 120 },
  }), /diastolic/);
  assert.throws(() => engine.evaluate({
    context: { metric: MetricType.GLUCOSE, subtype: 'fasting', sex: PhysiologicalSex.MALE, ageYears: 30, interpretedAtMs: 0 },
    measurement: { value1: Number.NaN },
  }), /invalid canonical input/);
});

test('keeps multi-parameter conflicts safety-first', () => {
  const resolver = new DefaultRecommendationResolver();
  const combined = resolver.aggregate([
    {
      packageIds: ['NUT-UA-HIGH'],
      actionLevel: ActionLevel.CLINICAL_REVIEW,
      status: InterpretationStatus.HIGH,
      metric: MetricType.URIC_ACID,
    },
    {
      packageIds: ['NUT-HB-LOW'],
      actionLevel: ActionLevel.CLINICAL_REVIEW,
      status: InterpretationStatus.LOW,
      metric: MetricType.HEMOGLOBIN,
    },
  ]);
  assert.ok(combined.items.some((item) => item.key === 'nut.core.avoid.offal'));
  assert.ok(!combined.items.some((item) => item.key === 'nut.core.limit.red-meat'));
  assert.ok(combined.items.every((item) => Object.values(RecommendationGroup).includes(item.group)));
});
