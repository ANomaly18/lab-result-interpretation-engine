import 'package:lhp_interpretation_engine/lhp_interpretation_engine.dart';
import 'package:test/test.dart';

void main() {
  final resolver = DefaultRecommendationResolver();

  test('all clinical package ids resolve', () {
    const ids = [
      'NUT-BASE-HEALTHY',
      'NUT-UA-NORMAL',
      'NUT-UA-HIGH',
      'NUT-UA-LOW',
      'NUT-GLU-VERY-LOW',
      'NUT-GLU-LOW',
      'NUT-GLU-NORMAL',
      'NUT-GLU-CAUTION',
      'NUT-GLU-HIGH',
      'NUT-HB-NORMAL',
      'NUT-HB-LOW',
      'NUT-HB-HIGH',
      'NUT-LIPID-NORMAL',
      'NUT-LIPID-CAUTION',
      'NUT-LIPID-HIGH',
      'NUT-BP-NORMAL',
      'NUT-BP-CAUTION',
      'NUT-BP-HIGH',
      'NUT-BP-LOW',
      'NUT-BMI-NORMAL',
      'NUT-BMI-LOW',
      'NUT-BMI-CAUTION',
      'NUT-BMI-HIGH',
    ];
    for (final id in ids) {
      expect(resolver.resolvePackage(id).items, isNotEmpty);
    }
  });

  test('dedupes identical keys across packages', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-GLU-HIGH', 'NUT-BMI-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'glucose',
      ),
      const InterpretationRecommendationInput(
        packageIds: ['NUT-BMI-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'bmi',
      ),
    ]);
    final keys = unified.items.map((e) => e.key).toList();
    expect(keys.toSet().length, keys.length);
    expect(
      unified.items.any((e) => e.key == 'nut.core.avoid.daily-ssb'),
      isTrue,
    );
  });

  test('urgent glucose keeps safety and limits routine sugar conflict', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-GLU-VERY-LOW'],
        actionLevel: ActionLevel.urgentCare,
        status: InterpretationStatus.veryLow,
        metric: 'glucose',
      ),
      const InterpretationRecommendationInput(
        packageIds: ['NUT-GLU-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'glucose',
      ),
    ]);

    expect(unified.isUrgentSafetyMode, isTrue);
    expect(
      unified.items.any(
        (e) => e.key == 'nut.glu.safety.fast-carbs-if-conscious',
      ),
      isTrue,
    );
    expect(
      unified.items.any((e) => e.key == 'nut.core.avoid.daily-ssb'),
      isFalse,
    );
    expect(unified.highestActionLevel, ActionLevel.urgentCare);
  });

  test('Hb low + UA high prefers fish/poultry/plant and keeps avoid offal', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-HB-LOW'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.low,
        metric: 'hemoglobin',
      ),
      const InterpretationRecommendationInput(
        packageIds: ['NUT-UA-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'uricAcid',
      ),
    ]);

    final keys = unified.items.map((e) => e.key).toSet();
    expect(keys.contains('nut.core.avoid.offal'), isTrue);
    expect(keys.contains('nut.core.prefer.fish-poultry'), isTrue);
    expect(keys.contains('nut.core.prefer.plant-protein'), isTrue);
    expect(keys.contains('nut.core.prefer.vitamin-c-foods'), isTrue);
    expect(keys.contains('nut.core.limit.red-meat'), isFalse);
    expect(keys.contains('nut.core.avoid.iron-supplement-self'), isTrue);
  });

  test('BP high never suggests potassium salt substitute', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-BP-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'bloodPressure',
      ),
    ]);
    expect(
      unified.items.any((e) => e.key == 'nut.core.avoid.potassium-salt-auto'),
      isTrue,
    );
    expect(
      unified.disclaimers,
      contains(NutritionCatalog2026.kidneyCautionDisclaimer),
    );
  });

  test('BP low never auto-increases salt', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-BP-LOW'],
        actionLevel: ActionLevel.selfCare,
        status: InterpretationStatus.low,
        metric: 'bloodPressure',
      ),
    ]);
    expect(
      unified.items.any((e) => e.key == 'nut.core.avoid.add-salt-for-low-bp'),
      isTrue,
    );
    expect(unified.items.any((e) => e.tags.contains('add-salt')), isFalse);
  });

  test('BMI low + glucose high uses quality energy path', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-BMI-LOW'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.low,
        metric: 'bmi',
      ),
      const InterpretationRecommendationInput(
        packageIds: ['NUT-GLU-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'glucose',
      ),
    ]);
    final keys = unified.items.map((e) => e.key).toSet();
    expect(keys.contains('nut.core.prefer.regular-meals'), isTrue);
    expect(keys.contains('nut.core.prefer.lean-protein'), isTrue);
    expect(keys.contains('nut.core.avoid.daily-ssb'), isTrue);
  });

  test('dashboard limit caps prefer/limit/avoid counts', () {
    final unified = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-GLU-HIGH', 'NUT-BP-HIGH', 'NUT-LIPID-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'glucose',
      ),
    ], dashboardLimit: true);

    expect(
      unified.items.where((e) => e.group == RecommendationGroup.prefer).length,
      lessThanOrEqualTo(3),
    );
    expect(
      unified.items.where((e) => e.group == RecommendationGroup.limit).length,
      lessThanOrEqualTo(3),
    );
    expect(
      unified.items.where((e) => e.group == RecommendationGroup.avoid).length,
      lessThanOrEqualTo(2),
    );
  });

  test('empty latest falls back to base healthy', () {
    final unified = resolver.aggregate(const []);
    expect(unified.items, isNotEmpty);
    expect(unified.objectAdvices, isNotEmpty);
    expect(unified.contentPackVersion, NutritionCatalog2026.contentPackVersion);
  });

  test('every interpretation package has concrete object guidance', () {
    const ids = [
      'NUT-BASE-HEALTHY',
      'NUT-UA-NORMAL',
      'NUT-UA-HIGH',
      'NUT-UA-LOW',
      'NUT-GLU-VERY-LOW',
      'NUT-GLU-LOW',
      'NUT-GLU-NORMAL',
      'NUT-GLU-CAUTION',
      'NUT-GLU-HIGH',
      'NUT-HB-NORMAL',
      'NUT-HB-LOW',
      'NUT-HB-HIGH',
      'NUT-LIPID-NORMAL',
      'NUT-LIPID-CAUTION',
      'NUT-LIPID-HIGH',
      'NUT-BP-NORMAL',
      'NUT-BP-CAUTION',
      'NUT-BP-HIGH',
      'NUT-BP-LOW',
      'NUT-BMI-NORMAL',
      'NUT-BMI-LOW',
      'NUT-BMI-CAUTION',
      'NUT-BMI-HIGH',
    ];
    for (final id in ids) {
      final unified = resolver.resolvePackages([id]);
      expect(unified.objectAdvices, isNotEmpty, reason: id);
      expect(
        unified.objectAdvices.every((advice) => advice.sourceIds.isNotEmpty),
        isTrue,
        reason: id,
      );
    }
  });

  test('2026.4 pack keeps every generated object reachable', () {
    expect(NutritionObjectExpansion2026.objects, hasLength(66));
    expect(
      NutritionObjectExpansion2026.objects.keys.toSet(),
      hasLength(NutritionObjectExpansion2026.objects.length),
    );
    expect(NutritionObjectCatalog2026.objects, hasLength(103));

    final packageObjects = NutritionObjectCatalog2026.forPackages(
      NutritionObjectExpansion2026.packageAdviceKeys.keys,
    );
    final reachableIds =
        packageObjects.map((advice) => advice.objectId).toSet();
    expect(
      reachableIds,
      containsAll(NutritionObjectExpansion2026.objects.keys),
    );
    expect(
      NutritionObjectExpansion2026.advices.every(
        (advice) =>
            advice.sourceIds.isNotEmpty && advice.imageAsset.endsWith('.webp'),
      ),
      isTrue,
    );
  });

  test('object conflict rules preserve safety boundaries', () {
    final mixed = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-HB-LOW'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.low,
        metric: 'hemoglobin',
      ),
      const InterpretationRecommendationInput(
        packageIds: ['NUT-UA-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'uricAcid',
      ),
    ]);
    expect(
      mixed.objectAdvices.any((advice) => advice.objectId == 'food.offal'),
      isTrue,
    );
    expect(
      mixed.objectAdvices.any((advice) => advice.key == 'obj.ua.high.beef'),
      isFalse,
    );

    final urgent = resolver.aggregate([
      const InterpretationRecommendationInput(
        packageIds: ['NUT-GLU-VERY-LOW'],
        actionLevel: ActionLevel.urgentCare,
        status: InterpretationStatus.veryLow,
        metric: 'glucose',
      ),
      const InterpretationRecommendationInput(
        packageIds: ['NUT-BP-HIGH'],
        actionLevel: ActionLevel.clinicalReview,
        status: InterpretationStatus.high,
        metric: 'bloodPressure',
      ),
    ]);
    expect(
      urgent.objectAdvices.every(
        (advice) => advice.key.startsWith('obj.glu.low.'),
      ),
      isTrue,
    );
  });
}
