import 'nutrition_object_expansion_2026.dart';
import 'recommendation_models.dart';

/// Concrete, locally bundled nutrition examples for content pack 2026.4.
/// The catalog is intentionally conservative: an object is an example within
/// a pattern, never a treatment or a diagnosis.
abstract final class NutritionObjectCatalog2026 {
  static const contentPackVersion = 'nutrition-2026.4';

  static const baseNamesId = <String, String>{
    'drink.water': 'Air putih',
    'food.tempe': 'Tempe',
    'food.tofu': 'Tahu',
    'food.egg': 'Telur',
    'food.fish': 'Ikan',
    'food.chicken': 'Ayam tanpa kulit',
    'food.lean-beef': 'Daging sapi tanpa banyak lemak',
    'drink.lowfat-milk': 'Susu rendah lemak',
    'food.yogurt': 'Yoghurt rendah lemak',
    'food.vegetables': 'Sayuran beragam',
    'food.papaya': 'Pepaya',
    'food.guava': 'Jambu biji',
    'food.orange': 'Jeruk',
    'food.tomato': 'Tomat',
    'food.oats': 'Oat',
    'food.brown-rice': 'Nasi merah',
    'food.beans': 'Kacang-kacangan',
    'food.nuts': 'Kacang dan biji',
    'food.avocado': 'Alpukat',
    'food.instant-noodles': 'Mi instan',
    'food.salted-fish': 'Ikan asin',
    'food.sausage': 'Sosis',
    'food.fried-food': 'Gorengan',
    'food.butter': 'Mentega',
    'food.coconut-milk': 'Santan kental',
    'drink.soda': 'Soda biasa',
    'drink.sweet-tea': 'Teh manis',
    'drink.beer': 'Bir/minuman beralkohol',
    'food.offal': 'Jeroan',
    'safety.glucose-tablets': 'Tablet glukosa',
    'safety.glucose-gel': 'Gel glukosa',
    'safety.sugar-honey': 'Gula atau madu',
    'food.chocolate-peanut-butter': 'Cokelat atau selai kacang',
    'product.potassium-salt': 'Garam pengganti tinggi kalium',
    'product.iron-supplement': 'Suplemen zat besi',
    'product.detox': 'Produk detoks',
    'product.slimming-pills': 'Pil pelangsing',
  };

  static const baseNamesEn = <String, String>{
    'drink.water': 'Water',
    'food.tempe': 'Tempeh',
    'food.tofu': 'Tofu',
    'food.egg': 'Egg',
    'food.fish': 'Fish',
    'food.chicken': 'Skinless chicken',
    'food.lean-beef': 'Lean beef',
    'drink.lowfat-milk': 'Low-fat milk',
    'food.yogurt': 'Low-fat yogurt',
    'food.vegetables': 'A variety of vegetables',
    'food.papaya': 'Papaya',
    'food.guava': 'Guava',
    'food.orange': 'Orange',
    'food.tomato': 'Tomato',
    'food.oats': 'Oats',
    'food.brown-rice': 'Brown rice',
    'food.beans': 'Beans and legumes',
    'food.nuts': 'Nuts and seeds',
    'food.avocado': 'Avocado',
    'food.instant-noodles': 'Instant noodles',
    'food.salted-fish': 'Salted fish',
    'food.sausage': 'Sausage',
    'food.fried-food': 'Fried food',
    'food.butter': 'Butter',
    'food.coconut-milk': 'Thick coconut milk',
    'drink.soda': 'Regular soda',
    'drink.sweet-tea': 'Sweet tea',
    'drink.beer': 'Beer/alcohol',
    'food.offal': 'Organ meats',
    'safety.glucose-tablets': 'Glucose tablets',
    'safety.glucose-gel': 'Glucose gel',
    'safety.sugar-honey': 'Sugar or honey',
    'food.chocolate-peanut-butter': 'Chocolate or peanut butter',
    'product.potassium-salt': 'Potassium-based salt substitute',
    'product.iron-supplement': 'Iron supplement',
    'product.detox': 'Detox product',
    'product.slimming-pills': 'Slimming pills',
  };

  /// Indonesian display name for a bundled recommendation object.
  static String? nameId(String objectId) =>
      baseNamesId[objectId] ?? NutritionObjectExpansion2026.namesId[objectId];

  /// English display name for a bundled recommendation object.
  static String? nameEn(String objectId) =>
      baseNamesEn[objectId] ?? NutritionObjectExpansion2026.namesEn[objectId];

  /// Neutral Indonesian description of the object's generated image.
  static String? imageDescriptionId(String objectId) {
    final name = nameId(objectId);
    return name == null
        ? null
        : 'Ilustrasi studio $name yang diletakkan di tengah dengan latar putih polos.';
  }

  /// Neutral English description of the object's generated image.
  static String? imageDescriptionEn(String objectId) {
    final name = nameEn(objectId);
    return name == null
        ? null
        : 'Studio illustration of $name, centered on a plain white background.';
  }

  static const _objects = <NutritionObject>[
    NutritionObject(
      id: 'drink.water',
      nameKey: 'nutrition.object.water.name',
      imageAsset: 'assets/images/recommendations/water.webp',
      imageAltKey: 'nutrition.object.water.alt',
    ),
    NutritionObject(
      id: 'food.tempe',
      nameKey: 'nutrition.object.tempe.name',
      imageAsset: 'assets/images/recommendations/tempe.webp',
      imageAltKey: 'nutrition.object.tempe.alt',
    ),
    NutritionObject(
      id: 'food.tofu',
      nameKey: 'nutrition.object.tofu.name',
      imageAsset: 'assets/images/recommendations/tofu.webp',
      imageAltKey: 'nutrition.object.tofu.alt',
    ),
    NutritionObject(
      id: 'food.egg',
      nameKey: 'nutrition.object.egg.name',
      imageAsset: 'assets/images/recommendations/egg.webp',
      imageAltKey: 'nutrition.object.egg.alt',
    ),
    NutritionObject(
      id: 'food.fish',
      nameKey: 'nutrition.object.fish.name',
      imageAsset: 'assets/images/recommendations/fish.webp',
      imageAltKey: 'nutrition.object.fish.alt',
    ),
    NutritionObject(
      id: 'food.chicken',
      nameKey: 'nutrition.object.chicken.name',
      imageAsset: 'assets/images/recommendations/chicken.webp',
      imageAltKey: 'nutrition.object.chicken.alt',
    ),
    NutritionObject(
      id: 'food.lean-beef',
      nameKey: 'nutrition.object.leanBeef.name',
      imageAsset: 'assets/images/recommendations/lean-beef.webp',
      imageAltKey: 'nutrition.object.leanBeef.alt',
    ),
    NutritionObject(
      id: 'drink.lowfat-milk',
      nameKey: 'nutrition.object.lowfatMilk.name',
      imageAsset: 'assets/images/recommendations/lowfat-milk.webp',
      imageAltKey: 'nutrition.object.lowfatMilk.alt',
    ),
    NutritionObject(
      id: 'food.yogurt',
      nameKey: 'nutrition.object.yogurt.name',
      imageAsset: 'assets/images/recommendations/yogurt.webp',
      imageAltKey: 'nutrition.object.yogurt.alt',
    ),
    NutritionObject(
      id: 'food.vegetables',
      nameKey: 'nutrition.object.vegetables.name',
      imageAsset: 'assets/images/recommendations/vegetables.webp',
      imageAltKey: 'nutrition.object.vegetables.alt',
    ),
    NutritionObject(
      id: 'food.papaya',
      nameKey: 'nutrition.object.papaya.name',
      imageAsset: 'assets/images/recommendations/papaya.webp',
      imageAltKey: 'nutrition.object.papaya.alt',
    ),
    NutritionObject(
      id: 'food.guava',
      nameKey: 'nutrition.object.guava.name',
      imageAsset: 'assets/images/recommendations/guava.webp',
      imageAltKey: 'nutrition.object.guava.alt',
    ),
    NutritionObject(
      id: 'food.orange',
      nameKey: 'nutrition.object.orange.name',
      imageAsset: 'assets/images/recommendations/orange.webp',
      imageAltKey: 'nutrition.object.orange.alt',
    ),
    NutritionObject(
      id: 'food.tomato',
      nameKey: 'nutrition.object.tomato.name',
      imageAsset: 'assets/images/recommendations/tomato.webp',
      imageAltKey: 'nutrition.object.tomato.alt',
    ),
    NutritionObject(
      id: 'food.oats',
      nameKey: 'nutrition.object.oats.name',
      imageAsset: 'assets/images/recommendations/oats.webp',
      imageAltKey: 'nutrition.object.oats.alt',
    ),
    NutritionObject(
      id: 'food.brown-rice',
      nameKey: 'nutrition.object.brownRice.name',
      imageAsset: 'assets/images/recommendations/brown-rice.webp',
      imageAltKey: 'nutrition.object.brownRice.alt',
    ),
    NutritionObject(
      id: 'food.beans',
      nameKey: 'nutrition.object.beans.name',
      imageAsset: 'assets/images/recommendations/beans.webp',
      imageAltKey: 'nutrition.object.beans.alt',
    ),
    NutritionObject(
      id: 'food.nuts',
      nameKey: 'nutrition.object.nuts.name',
      imageAsset: 'assets/images/recommendations/nuts.webp',
      imageAltKey: 'nutrition.object.nuts.alt',
    ),
    NutritionObject(
      id: 'food.avocado',
      nameKey: 'nutrition.object.avocado.name',
      imageAsset: 'assets/images/recommendations/avocado.webp',
      imageAltKey: 'nutrition.object.avocado.alt',
    ),
    NutritionObject(
      id: 'food.instant-noodles',
      nameKey: 'nutrition.object.instantNoodles.name',
      imageAsset: 'assets/images/recommendations/instant-noodles.webp',
      imageAltKey: 'nutrition.object.instantNoodles.alt',
    ),
    NutritionObject(
      id: 'food.salted-fish',
      nameKey: 'nutrition.object.saltedFish.name',
      imageAsset: 'assets/images/recommendations/salted-fish.webp',
      imageAltKey: 'nutrition.object.saltedFish.alt',
    ),
    NutritionObject(
      id: 'food.sausage',
      nameKey: 'nutrition.object.sausage.name',
      imageAsset: 'assets/images/recommendations/sausage.webp',
      imageAltKey: 'nutrition.object.sausage.alt',
    ),
    NutritionObject(
      id: 'food.fried-food',
      nameKey: 'nutrition.object.friedFood.name',
      imageAsset: 'assets/images/recommendations/fried-food.webp',
      imageAltKey: 'nutrition.object.friedFood.alt',
    ),
    NutritionObject(
      id: 'food.butter',
      nameKey: 'nutrition.object.butter.name',
      imageAsset: 'assets/images/recommendations/butter.webp',
      imageAltKey: 'nutrition.object.butter.alt',
    ),
    NutritionObject(
      id: 'food.coconut-milk',
      nameKey: 'nutrition.object.coconutMilk.name',
      imageAsset: 'assets/images/recommendations/coconut-milk.webp',
      imageAltKey: 'nutrition.object.coconutMilk.alt',
    ),
    NutritionObject(
      id: 'drink.soda',
      nameKey: 'nutrition.object.soda.name',
      imageAsset: 'assets/images/recommendations/soda.webp',
      imageAltKey: 'nutrition.object.soda.alt',
    ),
    NutritionObject(
      id: 'drink.sweet-tea',
      nameKey: 'nutrition.object.sweetTea.name',
      imageAsset: 'assets/images/recommendations/sweet-tea.webp',
      imageAltKey: 'nutrition.object.sweetTea.alt',
    ),
    NutritionObject(
      id: 'drink.beer',
      nameKey: 'nutrition.object.beer.name',
      imageAsset: 'assets/images/recommendations/beer.webp',
      imageAltKey: 'nutrition.object.beer.alt',
    ),
    NutritionObject(
      id: 'food.offal',
      nameKey: 'nutrition.object.offal.name',
      imageAsset: 'assets/images/recommendations/offal.webp',
      imageAltKey: 'nutrition.object.offal.alt',
    ),
    NutritionObject(
      id: 'safety.glucose-tablets',
      nameKey: 'nutrition.object.glucoseTablets.name',
      imageAsset: 'assets/images/recommendations/glucose-tablets.webp',
      imageAltKey: 'nutrition.object.glucoseTablets.alt',
    ),
    NutritionObject(
      id: 'safety.glucose-gel',
      nameKey: 'nutrition.object.glucoseGel.name',
      imageAsset: 'assets/images/recommendations/glucose-gel.webp',
      imageAltKey: 'nutrition.object.glucoseGel.alt',
    ),
    NutritionObject(
      id: 'safety.sugar-honey',
      nameKey: 'nutrition.object.sugarHoney.name',
      imageAsset: 'assets/images/recommendations/sugar-honey.webp',
      imageAltKey: 'nutrition.object.sugarHoney.alt',
    ),
    NutritionObject(
      id: 'food.chocolate-peanut-butter',
      nameKey: 'nutrition.object.chocolatePeanutButter.name',
      imageAsset: 'assets/images/recommendations/chocolate-peanut-butter.webp',
      imageAltKey: 'nutrition.object.chocolatePeanutButter.alt',
    ),
    NutritionObject(
      id: 'product.potassium-salt',
      nameKey: 'nutrition.object.potassiumSalt.name',
      imageAsset: 'assets/images/recommendations/potassium-salt.webp',
      imageAltKey: 'nutrition.object.potassiumSalt.alt',
    ),
    NutritionObject(
      id: 'product.iron-supplement',
      nameKey: 'nutrition.object.ironSupplement.name',
      imageAsset: 'assets/images/recommendations/iron-supplement.webp',
      imageAltKey: 'nutrition.object.ironSupplement.alt',
    ),
    NutritionObject(
      id: 'product.detox',
      nameKey: 'nutrition.object.detox.name',
      imageAsset: 'assets/images/recommendations/detox-product.webp',
      imageAltKey: 'nutrition.object.detox.alt',
    ),
    NutritionObject(
      id: 'product.slimming-pills',
      nameKey: 'nutrition.object.slimmingPills.name',
      imageAsset: 'assets/images/recommendations/slimming-pills.webp',
      imageAltKey: 'nutrition.object.slimmingPills.alt',
    ),
  ];

  static final Map<String, NutritionObject> objects = {
    for (final object in _objects) object.id: object,
    ...NutritionObjectExpansion2026.objects,
  };

  static RecommendationObjectAdvice _a(
    String key,
    String objectId,
    RecommendationGroup group,
    int priority,
    String reasonKey,
    List<String> sourceIds,
  ) {
    final object = objects[objectId];
    if (object == null) throw StateError('unknown nutrition object $objectId');
    return RecommendationObjectAdvice(
      key: key,
      objectId: object.id,
      nameKey: object.nameKey,
      imageAsset: object.imageAsset,
      imageAltKey: object.imageAltKey,
      group: group,
      priority: priority,
      reasonKey: reasonKey,
      sourceIds: sourceIds,
      conflictKey: object.id,
    );
  }

  static final List<RecommendationObjectAdvice> _allAdvices = [
    // Shared healthy pattern.
    _a(
      'obj.base.water',
      'drink.water',
      RecommendationGroup.prefer,
      100,
      'water',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.base.tempe',
      'food.tempe',
      RecommendationGroup.prefer,
      96,
      'plantProtein',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.base.tofu',
      'food.tofu',
      RecommendationGroup.prefer,
      95,
      'plantProtein',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.base.vegetables',
      'food.vegetables',
      RecommendationGroup.prefer,
      94,
      'vegetables',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.base.papaya',
      'food.papaya',
      RecommendationGroup.prefer,
      92,
      'wholeFruit',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.base.oats',
      'food.oats',
      RecommendationGroup.prefer,
      91,
      'wholeGrain',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.base.soda',
      'drink.soda',
      RecommendationGroup.limit,
      86,
      'sugaryDrink',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026', 'SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.base.fried',
      'food.fried-food',
      RecommendationGroup.limit,
      84,
      'ultraProcessed',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026', 'SRC-NUT-AHA-DIET-2026'],
    ),
    _a(
      'obj.base.detox',
      'product.detox',
      RecommendationGroup.avoid,
      100,
      'detoxClaim',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),

    // Uric acid.
    _a(
      'obj.ua.normal.milk',
      'drink.lowfat-milk',
      RecommendationGroup.prefer,
      88,
      'lowFatDairy',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.normal.yogurt',
      'food.yogurt',
      RecommendationGroup.prefer,
      87,
      'lowFatDairy',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.normal.beef',
      'food.lean-beef',
      RecommendationGroup.limit,
      70,
      'redMeat',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.normal.fish',
      'food.fish',
      RecommendationGroup.limit,
      68,
      'seafoodPurine',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.normal.beer',
      'drink.beer',
      RecommendationGroup.limit,
      65,
      'alcohol',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.milk',
      'drink.lowfat-milk',
      RecommendationGroup.prefer,
      88,
      'lowFatDairy',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.yogurt',
      'food.yogurt',
      RecommendationGroup.prefer,
      87,
      'lowFatDairy',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.beef',
      'food.lean-beef',
      RecommendationGroup.limit,
      74,
      'redMeat',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.fish',
      'food.fish',
      RecommendationGroup.limit,
      72,
      'seafoodPurine',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.soda',
      'drink.soda',
      RecommendationGroup.limit,
      71,
      'fructose',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.offal',
      'food.offal',
      RecommendationGroup.avoid,
      100,
      'offal',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),
    _a(
      'obj.ua.high.beer',
      'drink.beer',
      RecommendationGroup.avoid,
      98,
      'alcohol',
      ['SRC-CLIN-ACR-GOUT', 'SRC-CLIN-CDC-GOUT'],
    ),

    // Low glucose safety.
    _a(
      'obj.glu.low.tablets',
      'safety.glucose-tablets',
      RecommendationGroup.prefer,
      120,
      'fastCarb',
      ['SRC-CLIN-ADA-2026-HYPO'],
    ),
    _a(
      'obj.glu.low.gel',
      'safety.glucose-gel',
      RecommendationGroup.prefer,
      119,
      'fastCarb',
      ['SRC-CLIN-ADA-2026-HYPO'],
    ),
    _a(
      'obj.glu.low.sugar',
      'safety.sugar-honey',
      RecommendationGroup.prefer,
      118,
      'fastCarb',
      ['SRC-CLIN-ADA-2026-HYPO'],
    ),
    _a(
      'obj.glu.low.soda',
      'drink.soda',
      RecommendationGroup.prefer,
      117,
      'fastCarb',
      ['SRC-CLIN-ADA-2026-HYPO'],
    ),
    _a(
      'obj.glu.low.chocolate',
      'food.chocolate-peanut-butter',
      RecommendationGroup.limit,
      80,
      'slowCarb',
      ['SRC-CLIN-ADA-2026-HYPO'],
    ),
    _a(
      'obj.glu.normal.egg',
      'food.egg',
      RecommendationGroup.prefer,
      85,
      'leanProtein',
      ['SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.glu.normal.fish',
      'food.fish',
      RecommendationGroup.prefer,
      84,
      'leanProtein',
      ['SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.glu.normal.rice',
      'food.brown-rice',
      RecommendationGroup.prefer,
      83,
      'qualityCarb',
      ['SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.glu.normal.sweetTea',
      'drink.sweet-tea',
      RecommendationGroup.limit,
      78,
      'sugaryDrink',
      ['SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.glu.high.sweetTea',
      'drink.sweet-tea',
      RecommendationGroup.limit,
      84,
      'sugaryDrink',
      ['SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.glu.high.noodles',
      'food.instant-noodles',
      RecommendationGroup.limit,
      81,
      'refinedCarb',
      ['SRC-NUT-ADA-EATING'],
    ),
    _a(
      'obj.glu.high.soda',
      'drink.soda',
      RecommendationGroup.avoid,
      100,
      'sugaryDrink',
      ['SRC-NUT-ADA-EATING'],
    ),

    // Hemoglobin.
    _a(
      'obj.hb.low.fish',
      'food.fish',
      RecommendationGroup.prefer,
      98,
      'ironFood',
      ['SRC-NUT-NIH-IRON', 'SRC-NUT-NHLBI-IRON-ANAEMIA'],
    ),
    _a(
      'obj.hb.low.chicken',
      'food.chicken',
      RecommendationGroup.prefer,
      96,
      'ironFood',
      ['SRC-NUT-NIH-IRON', 'SRC-NUT-NHLBI-IRON-ANAEMIA'],
    ),
    _a(
      'obj.hb.low.beef',
      'food.lean-beef',
      RecommendationGroup.prefer,
      92,
      'ironFood',
      ['SRC-NUT-NIH-IRON', 'SRC-NUT-NHLBI-IRON-ANAEMIA'],
    ),
    _a(
      'obj.hb.low.tempe',
      'food.tempe',
      RecommendationGroup.prefer,
      90,
      'plantIron',
      ['SRC-NUT-NIH-IRON', 'SRC-NUT-NHLBI-IRON-ANAEMIA'],
    ),
    _a(
      'obj.hb.low.tofu',
      'food.tofu',
      RecommendationGroup.prefer,
      89,
      'plantIron',
      ['SRC-NUT-NIH-IRON', 'SRC-NUT-NHLBI-IRON-ANAEMIA'],
    ),
    _a(
      'obj.hb.low.guava',
      'food.guava',
      RecommendationGroup.prefer,
      87,
      'vitaminC',
      ['SRC-NUT-NIH-VITAMIN-C', 'SRC-NUT-WHO-ANAEMIA-2025'],
    ),
    _a(
      'obj.hb.low.orange',
      'food.orange',
      RecommendationGroup.prefer,
      86,
      'vitaminC',
      ['SRC-NUT-NIH-VITAMIN-C', 'SRC-NUT-WHO-ANAEMIA-2025'],
    ),
    _a(
      'obj.hb.low.papaya',
      'food.papaya',
      RecommendationGroup.prefer,
      85,
      'vitaminC',
      ['SRC-NUT-NIH-VITAMIN-C', 'SRC-NUT-WHO-ANAEMIA-2025'],
    ),
    _a(
      'obj.hb.low.sweetTea',
      'drink.sweet-tea',
      RecommendationGroup.limit,
      70,
      'ironTiming',
      ['SRC-NUT-WHO-ANAEMIA-2025', 'SRC-NUT-NHLBI-IRON-ANAEMIA'],
    ),
    _a(
      'obj.hb.low.supplement',
      'product.iron-supplement',
      RecommendationGroup.avoid,
      100,
      'selfSupplement',
      ['SRC-NUT-NIH-IRON'],
    ),

    // Total cholesterol.
    _a(
      'obj.lipid.prefer.beans',
      'food.beans',
      RecommendationGroup.prefer,
      93,
      'solubleFiber',
      ['SRC-NUT-AHA-DIET-2026', 'SRC-NUT-AHA-SAT-FAT'],
    ),
    _a(
      'obj.lipid.prefer.nuts',
      'food.nuts',
      RecommendationGroup.prefer,
      91,
      'unsaturatedFat',
      ['SRC-NUT-AHA-DIET-2026', 'SRC-NUT-AHA-SAT-FAT'],
    ),
    _a(
      'obj.lipid.prefer.avocado',
      'food.avocado',
      RecommendationGroup.prefer,
      90,
      'unsaturatedFat',
      ['SRC-NUT-AHA-DIET-2026', 'SRC-NUT-AHA-SAT-FAT'],
    ),
    _a(
      'obj.lipid.limit.butter',
      'food.butter',
      RecommendationGroup.limit,
      82,
      'saturatedFat',
      ['SRC-NUT-AHA-SAT-FAT'],
    ),
    _a(
      'obj.lipid.limit.coconut',
      'food.coconut-milk',
      RecommendationGroup.limit,
      80,
      'saturatedFat',
      ['SRC-NUT-AHA-SAT-FAT'],
    ),
    _a(
      'obj.lipid.limit.fried',
      'food.fried-food',
      RecommendationGroup.limit,
      78,
      'saturatedFat',
      ['SRC-NUT-AHA-SAT-FAT'],
    ),
    _a(
      'obj.lipid.limit.sausage',
      'food.sausage',
      RecommendationGroup.limit,
      77,
      'processedFat',
      ['SRC-NUT-AHA-DIET-2026'],
    ),

    // Blood pressure.
    _a(
      'obj.bp.prefer.tomato',
      'food.tomato',
      RecommendationGroup.prefer,
      89,
      'freshFood',
      ['SRC-NUT-NHLBI-DASH'],
    ),
    _a(
      'obj.bp.prefer.yogurt',
      'food.yogurt',
      RecommendationGroup.prefer,
      86,
      'dashPattern',
      ['SRC-NUT-NHLBI-DASH'],
    ),
    _a(
      'obj.bp.limit.saltedFish',
      'food.salted-fish',
      RecommendationGroup.limit,
      89,
      'sodium',
      ['SRC-NUT-WHO-SODIUM-2026', 'SRC-NUT-NHLBI-DASH'],
    ),
    _a(
      'obj.bp.limit.noodles',
      'food.instant-noodles',
      RecommendationGroup.limit,
      88,
      'sodium',
      ['SRC-NUT-WHO-SODIUM-2026', 'SRC-NUT-NHLBI-DASH'],
    ),
    _a(
      'obj.bp.limit.sausage',
      'food.sausage',
      RecommendationGroup.limit,
      86,
      'sodium',
      ['SRC-NUT-WHO-SODIUM-2026', 'SRC-NUT-NHLBI-DASH'],
    ),
    _a(
      'obj.bp.avoid.potassiumSalt',
      'product.potassium-salt',
      RecommendationGroup.avoid,
      100,
      'potassiumCaution',
      ['SRC-NUT-NHLBI-DASH'],
    ),
    _a(
      'obj.bp.avoid.beer',
      'drink.beer',
      RecommendationGroup.avoid,
      96,
      'alcohol',
      ['SRC-NUT-AHA-DIET-2026'],
    ),
    _a(
      'obj.bp.low.water',
      'drink.water',
      RecommendationGroup.prefer,
      100,
      'lowBpHydration',
      ['SRC-CLIN-AHA-LOW-BP'],
    ),
    _a(
      'obj.bp.low.egg',
      'food.egg',
      RecommendationGroup.prefer,
      82,
      'regularMeals',
      ['SRC-CLIN-AHA-LOW-BP'],
    ),

    // BMI.
    _a(
      'obj.bmi.low.egg',
      'food.egg',
      RecommendationGroup.prefer,
      95,
      'nutrientDense',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.low.chicken',
      'food.chicken',
      RecommendationGroup.prefer,
      94,
      'nutrientDense',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.low.nuts',
      'food.nuts',
      RecommendationGroup.prefer,
      93,
      'healthyCalories',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.low.avocado',
      'food.avocado',
      RecommendationGroup.prefer,
      92,
      'healthyCalories',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.low.yogurt',
      'food.yogurt',
      RecommendationGroup.prefer,
      90,
      'nutrientDense',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.low.soda',
      'drink.soda',
      RecommendationGroup.limit,
      70,
      'qualityCalories',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.low.slimming',
      'product.slimming-pills',
      RecommendationGroup.avoid,
      100,
      'noWeightProduct',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.normal.water',
      'drink.water',
      RecommendationGroup.prefer,
      90,
      'healthyPattern',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026'],
    ),
    _a(
      'obj.bmi.high.water',
      'drink.water',
      RecommendationGroup.prefer,
      90,
      'healthyPattern',
      ['SRC-NUT-WHO-HEALTHY-DIET-2026', 'SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.high.fried',
      'food.fried-food',
      RecommendationGroup.limit,
      84,
      'energyDense',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.high.sweetTea',
      'drink.sweet-tea',
      RecommendationGroup.limit,
      83,
      'sugaryDrink',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    _a(
      'obj.bmi.high.slimming',
      'product.slimming-pills',
      RecommendationGroup.avoid,
      100,
      'noWeightProduct',
      ['SRC-NUT-CDC-WEIGHT-2025'],
    ),
    ...NutritionObjectExpansion2026.advices,
  ];

  static final Map<String, RecommendationObjectAdvice> advices = {
    for (final advice in _allAdvices) advice.key: advice,
  };

  static const Map<String, List<String>> _packageAdviceKeys = {
    'NUT-BASE-HEALTHY': [
      'obj.base.water',
      'obj.base.tempe',
      'obj.base.tofu',
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.base.soda',
      'obj.base.fried',
      'obj.base.detox',
    ],
    'NUT-UA-NORMAL': [
      'obj.base.water',
      'obj.ua.normal.milk',
      'obj.ua.normal.yogurt',
      'obj.base.tempe',
      'obj.base.tofu',
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.ua.normal.beef',
      'obj.base.soda',
      'obj.ua.normal.beer',
    ],
    'NUT-UA-HIGH': [
      'obj.base.water',
      'obj.ua.high.milk',
      'obj.ua.high.yogurt',
      'obj.base.tempe',
      'obj.base.tofu',
      'obj.ua.high.beef',
      'obj.ua.high.fish',
      'obj.ua.high.soda',
      'obj.ua.high.offal',
      'obj.ua.high.beer',
    ],
    'NUT-UA-LOW': [
      'obj.base.water',
      'obj.base.tempe',
      'obj.base.tofu',
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.detox',
    ],
    'NUT-GLU-VERY-LOW': [
      'obj.glu.low.tablets',
      'obj.glu.low.gel',
      'obj.glu.low.sugar',
      'obj.glu.low.soda',
      'obj.glu.low.chocolate',
    ],
    'NUT-GLU-LOW': [
      'obj.glu.low.tablets',
      'obj.glu.low.gel',
      'obj.glu.low.sugar',
      'obj.glu.low.soda',
      'obj.glu.low.chocolate',
    ],
    'NUT-GLU-NORMAL': [
      'obj.base.water',
      'obj.base.vegetables',
      'obj.base.tempe',
      'obj.glu.normal.fish',
      'obj.glu.normal.egg',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.glu.normal.rice',
      'obj.glu.normal.sweetTea',
    ],
    'NUT-GLU-CAUTION': [
      'obj.base.water',
      'obj.base.vegetables',
      'obj.base.tempe',
      'obj.glu.normal.fish',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.glu.normal.rice',
      'obj.glu.high.sweetTea',
      'obj.glu.high.noodles',
      'obj.glu.high.soda',
    ],
    'NUT-GLU-HIGH': [
      'obj.base.water',
      'obj.base.vegetables',
      'obj.base.tempe',
      'obj.glu.normal.fish',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.glu.normal.rice',
      'obj.glu.high.sweetTea',
      'obj.glu.high.noodles',
      'obj.glu.high.soda',
    ],
    'NUT-HB-NORMAL': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.hb.low.fish',
      'obj.hb.low.tempe',
    ],
    'NUT-HB-LOW': [
      'obj.hb.low.fish',
      'obj.hb.low.chicken',
      'obj.hb.low.beef',
      'obj.hb.low.tempe',
      'obj.hb.low.tofu',
      'obj.hb.low.guava',
      'obj.hb.low.orange',
      'obj.hb.low.papaya',
      'obj.hb.low.sweetTea',
      'obj.hb.low.supplement',
    ],
    'NUT-HB-HIGH': ['obj.base.water', 'obj.base.vegetables', 'obj.base.papaya'],
    'NUT-LIPID-NORMAL': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.lipid.prefer.beans',
      'obj.lipid.prefer.nuts',
      'obj.lipid.prefer.avocado',
      'obj.lipid.limit.butter',
      'obj.lipid.limit.coconut',
      'obj.lipid.limit.fried',
    ],
    'NUT-LIPID-CAUTION': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.lipid.prefer.beans',
      'obj.lipid.prefer.nuts',
      'obj.lipid.prefer.avocado',
      'obj.lipid.limit.butter',
      'obj.lipid.limit.coconut',
      'obj.lipid.limit.fried',
      'obj.lipid.limit.sausage',
    ],
    'NUT-LIPID-HIGH': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.lipid.prefer.beans',
      'obj.lipid.prefer.nuts',
      'obj.lipid.prefer.avocado',
      'obj.lipid.limit.butter',
      'obj.lipid.limit.coconut',
      'obj.lipid.limit.fried',
      'obj.lipid.limit.sausage',
    ],
    'NUT-BP-NORMAL': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.base.tempe',
      'obj.bp.prefer.tomato',
      'obj.bp.prefer.yogurt',
      'obj.bp.limit.saltedFish',
      'obj.bp.limit.noodles',
      'obj.bp.limit.sausage',
    ],
    'NUT-BP-CAUTION': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.base.tempe',
      'obj.bp.prefer.tomato',
      'obj.bp.limit.saltedFish',
      'obj.bp.limit.noodles',
      'obj.bp.limit.sausage',
      'obj.bp.avoid.potassiumSalt',
    ],
    'NUT-BP-HIGH': [
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.oats',
      'obj.base.tempe',
      'obj.bp.prefer.tomato',
      'obj.bp.limit.saltedFish',
      'obj.bp.limit.noodles',
      'obj.bp.limit.sausage',
      'obj.bp.avoid.potassiumSalt',
      'obj.bp.avoid.beer',
    ],
    'NUT-BP-LOW': [
      'obj.bp.low.water',
      'obj.bp.low.egg',
      'obj.base.tempe',
      'obj.base.oats',
      'obj.bp.avoid.potassiumSalt',
    ],
    'NUT-BMI-NORMAL': [
      'obj.base.water',
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.tempe',
      'obj.base.oats',
      'obj.base.soda',
      'obj.base.fried',
    ],
    'NUT-BMI-LOW': [
      'obj.bmi.low.egg',
      'obj.bmi.low.chicken',
      'obj.base.tempe',
      'obj.base.tofu',
      'obj.bmi.low.nuts',
      'obj.bmi.low.avocado',
      'obj.bmi.low.yogurt',
      'obj.bmi.low.soda',
      'obj.bmi.low.slimming',
    ],
    'NUT-BMI-CAUTION': [
      'obj.base.water',
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.tempe',
      'obj.base.oats',
      'obj.bmi.high.fried',
      'obj.bmi.high.sweetTea',
      'obj.bmi.high.slimming',
    ],
    'NUT-BMI-HIGH': [
      'obj.bmi.high.water',
      'obj.base.vegetables',
      'obj.base.papaya',
      'obj.base.tempe',
      'obj.base.oats',
      'obj.bmi.high.fried',
      'obj.bmi.high.sweetTea',
      'obj.bmi.high.slimming',
    ],
  };

  static List<RecommendationObjectAdvice> forPackages(
    Iterable<String> packageIds, {
    bool resolveConflicts = false,
  }) {
    // Keep same-group examples distinct for an individual interpretation.
    // Combined multi-parameter guidance opts into cross-group conflict
    // resolution with the safety-first precedence below.
    final result = <String, RecommendationObjectAdvice>{};
    for (final packageId in packageIds) {
      final keys = [
        ...(_packageAdviceKeys[packageId] ?? const <String>[]),
        ...(NutritionObjectExpansion2026.packageAdviceKeys[packageId] ??
            const <String>[]),
      ];
      for (final key in keys) {
        final advice = advices[key];
        if (advice != null) {
          final dedupeKey =
              resolveConflicts
                  ? advice.conflictKey ?? advice.objectId
                  : '${advice.objectId}|${advice.group.name}';
          final current = result[dedupeKey];
          if (current == null ||
              (resolveConflicts
                  ? _adviceWins(advice, current)
                  : advice.priority > current.priority)) {
            result[dedupeKey] = advice;
          }
        }
      }
    }
    return result.values.toList(growable: false);
  }

  static bool _adviceWins(
    RecommendationObjectAdvice candidate,
    RecommendationObjectAdvice current,
  ) {
    final groupRank = _conflictRank(
      candidate.group,
    ).compareTo(_conflictRank(current.group));
    if (groupRank != 0) return groupRank > 0;
    return candidate.priority > current.priority;
  }

  static int _conflictRank(RecommendationGroup group) => switch (group) {
    RecommendationGroup.prefer => 1,
    RecommendationGroup.limit => 2,
    RecommendationGroup.avoid => 3,
    RecommendationGroup.safety => 4,
  };
}
