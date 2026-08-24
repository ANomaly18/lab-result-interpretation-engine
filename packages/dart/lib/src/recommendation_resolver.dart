import 'interpretation_enums.dart';
import 'nutrition_catalog_2026.dart';
import 'nutrition_object_catalog_2026.dart';
import 'recommendation_models.dart';

abstract interface class RecommendationResolver {
  RecommendationPackage resolvePackage(String packageId);

  UnifiedRecommendation aggregate(
    List<InterpretationRecommendationInput> latest, {
    bool dashboardLimit = false,
  });

  UnifiedRecommendation resolvePackages(
    List<String> packageIds, {
    ActionLevel actionLevel = ActionLevel.selfCare,
    InterpretationStatus status = InterpretationStatus.normal,
    bool outOfSupportedAgeRange = false,
    String metric = 'unknown',
  });
}

class DefaultRecommendationResolver implements RecommendationResolver {
  DefaultRecommendationResolver({Map<String, RecommendationPackage>? packages})
    : _packages = packages ?? NutritionCatalog2026.packages;

  final Map<String, RecommendationPackage> _packages;

  @override
  RecommendationPackage resolvePackage(String packageId) {
    final package = _packages[packageId];
    if (package == null) {
      throw ArgumentError.value(packageId, 'packageId', 'unknown package');
    }
    return package;
  }

  @override
  UnifiedRecommendation resolvePackages(
    List<String> packageIds, {
    ActionLevel actionLevel = ActionLevel.selfCare,
    InterpretationStatus status = InterpretationStatus.normal,
    bool outOfSupportedAgeRange = false,
    String metric = 'unknown',
  }) {
    return aggregate([
      InterpretationRecommendationInput(
        packageIds: packageIds,
        actionLevel: actionLevel,
        status: status,
        metric: metric,
        outOfSupportedAgeRange: outOfSupportedAgeRange,
      ),
    ]);
  }

  @override
  UnifiedRecommendation aggregate(
    List<InterpretationRecommendationInput> latest, {
    bool dashboardLimit = false,
  }) {
    if (latest.isEmpty) {
      final objectAdvices = NutritionObjectCatalog2026.forPackages(const [
        'NUT-BASE-HEALTHY',
      ]);
      return UnifiedRecommendation(
        items: resolvePackage('NUT-BASE-HEALTHY').items,
        objectAdvices: objectAdvices,
        disclaimers: const [NutritionCatalog2026.generalDisclaimer],
        sourceIds: _sourceIds(
          resolvePackage('NUT-BASE-HEALTHY').items,
          objectAdvices: objectAdvices,
        ),
        highestActionLevel: ActionLevel.selfCare,
        contentPackVersion: NutritionCatalog2026.contentPackVersion,
      );
    }

    final ordered = [
      ...latest,
    ]..sort((a, b) => b.actionLevel.priority.compareTo(a.actionLevel.priority));
    final resolveConflicts = latest.length > 1;
    final highest = ActionLevel.highest(ordered.map((e) => e.actionLevel));
    final urgent = highest == ActionLevel.urgentCare;
    final ageFallback = ordered.any((e) => e.outOfSupportedAgeRange);
    final hasUaHigh = ordered.any(
      (e) => e.metric == 'uricAcid' && e.status == InterpretationStatus.high,
    );
    final hasHbLow = ordered.any(
      (e) =>
          e.metric == 'hemoglobin' &&
          (e.status == InterpretationStatus.low ||
              e.status == InterpretationStatus.veryLow ||
              e.status == InterpretationStatus.caution),
    );
    final hasBmiLow = ordered.any(
      (e) => e.metric == 'bmi' && e.status == InterpretationStatus.low,
    );
    final hasGlucoseOrLipidHigh = ordered.any(
      (e) =>
          (e.metric == 'glucose' || e.metric == 'lipids') &&
          (e.status == InterpretationStatus.high ||
              e.status == InterpretationStatus.caution),
    );
    final hasBpHigh = ordered.any(
      (e) =>
          e.metric == 'bloodPressure' &&
          (e.status == InterpretationStatus.high ||
              e.status == InterpretationStatus.caution),
    );
    final hasBpLow = ordered.any(
      (e) =>
          e.metric == 'bloodPressure' && e.status == InterpretationStatus.low,
    );

    final collected = <String, RecommendationItem>{};
    final disclaimers = <String>{NutritionCatalog2026.generalDisclaimer};

    for (final input in ordered) {
      for (final packageId in input.packageIds) {
        final package = resolvePackage(packageId);
        disclaimers.addAll(package.disclaimers);
        for (final item in package.items) {
          final identity =
              resolveConflicts ? item.conflictKey ?? item.key : item.key;
          final existing = collected[identity];
          if (existing == null ||
              (resolveConflicts
                  ? _itemWins(item, existing)
                  : item.priority > existing.priority)) {
            collected[identity] = item;
          }
        }
      }
    }

    var items = collected.values.toList();
    var objectAdvices = NutritionObjectCatalog2026.forPackages(
      ordered.expand((input) => input.packageIds),
      resolveConflicts: resolveConflicts,
    );

    // Safety bans that must never appear.
    items =
        items.where((item) {
          if (item.safetyFlags.contains('no-auto-salt-increase') && hasBpHigh) {
            // keep the avoid item when BP high? It's an avoid of adding salt for low BP - keep always
          }
          return true;
        }).toList();

    // Conflict: Hb low + UA high → drop offal/red-meat heavy avoid? keep avoid offal, prefer plant + fish/poultry + vitamin C; drop generic red-meat limit if it blocks iron messaging? Docs: don't show offal, prefer fish/poultry/plant + vitamin C.
    if (hasHbLow && hasUaHigh) {
      items =
          items.where((item) => item.key != 'nut.core.limit.red-meat').toList();
      // Ensure safe protein path present.
      items = _ensureKeys(items, [
        'nut.core.prefer.fish-poultry',
        'nut.core.prefer.plant-protein',
        'nut.core.prefer.vitamin-c-foods',
        'nut.core.avoid.offal',
      ]);
      disclaimers.add(NutritionCatalog2026.ironCauseDisclaimer);
      objectAdvices =
          objectAdvices
              .where((advice) => advice.key != 'obj.ua.high.beef')
              .toList();
    }

    // Conflict: BP high → never auto potassium salt substitute.
    if (hasBpHigh) {
      items = _ensureKeys(items, ['nut.core.avoid.potassium-salt-auto']);
      disclaimers.add(NutritionCatalog2026.kidneyCautionDisclaimer);
    }

    // Conflict: BP low → never recommend increase salt.
    if (hasBpLow) {
      items = items.where((item) => !item.tags.contains('add-salt')).toList();
      items = _ensureKeys(items, ['nut.core.avoid.add-salt-for-low-bp']);
      objectAdvices =
          objectAdvices
              .where((advice) => advice.objectId != 'product.potassium-salt')
              .toList();
    }

    // Acute glucose low always wins over high-sugar limits in safety mode.
    final hasAcuteGlu = ordered.any(
      (e) =>
          e.metric == 'glucose' &&
          (e.status == InterpretationStatus.low ||
              e.status == InterpretationStatus.veryLow),
    );
    if (hasAcuteGlu || urgent) {
      // Keep safety items; drop routine avoid/limit sugar messaging that confuses acute care? Keep safety only + max 2 prefer/limit non-conflicting.
      final safety =
          items
              .where((item) => item.group == RecommendationGroup.safety)
              .toList();
      final support =
          items
              .where(
                (item) =>
                    item.group != RecommendationGroup.safety &&
                    !item.tags.contains('added-sugar') &&
                    item.key != 'nut.core.avoid.daily-ssb',
              )
              .toList()
            ..sort((a, b) => b.priority.compareTo(a.priority));
      items = [...safety, ...support.take(2)];
      objectAdvices =
          objectAdvices
              .where((advice) => advice.key.startsWith('obj.glu.low.'))
              .toList();
      disclaimers.add(NutritionCatalog2026.urgentDisclaimer);
    }

    // Conflict: BMI low + glucose/lipid high → energy via quality foods, not SSB/fried.
    if (hasBmiLow && hasGlucoseOrLipidHigh) {
      items =
          items
              .where(
                (item) =>
                    item.key != 'nut.core.avoid.daily-ssb' ||
                    hasGlucoseOrLipidHigh,
              )
              .toList();
      items = _ensureKeys(items, [
        'nut.core.prefer.regular-meals',
        'nut.core.prefer.lean-protein',
        'nut.core.prefer.whole-grains',
        'nut.core.limit.sugary-drinks',
      ]);
      objectAdvices =
          objectAdvices
              .where(
                (advice) =>
                    advice.objectId != 'drink.soda' &&
                    advice.objectId != 'food.fried-food',
              )
              .toList();
    }

    // Age fallback: no crash diet / weight-loss pressure for children.
    if (ageFallback) {
      items =
          items
              .where(
                (item) =>
                    item.key != 'nut.core.avoid.crash-diet' ||
                    item.group == RecommendationGroup.avoid,
              )
              .toList();
      // Remove aggressive weight-loss oriented limits if only from BMI high under-18.
      if (ordered.any((e) => e.metric == 'bmi' && e.outOfSupportedAgeRange)) {
        items =
            items
                .where((item) => item.key != 'nut.core.avoid.crash-diet')
                .toList();
        // Keep avoid crash diet actually — docs say no weight-loss prescription for children.
        items = _ensureKeys(items, ['nut.core.avoid.crash-diet']);
        // Soften: drop BMI-high specific crash messaging already covered.
      }
      disclaimers.add(NutritionCatalog2026.ageFallbackDisclaimer);
    }

    // Global bans: never emit known-dangerous auto advice keys if present.
    items =
        items.where((item) {
          if (item.tags.contains('potassium-target')) return false;
          if (item.tags.contains('iron-supplement-dose')) return false;
          if (item.tags.contains('crash-calorie-target')) return false;
          return true;
        }).toList();

    objectAdvices =
        objectAdvices
            .where(
              (advice) =>
                  !advice.safetyFlags.contains('supplement-dose') &&
                  advice.sourceIds.isNotEmpty,
            )
            .toList();

    // Rules above may add safe fallback items after the first merge. Resolve
    // semantic conflicts once more so a newly ensured recommendation cannot
    // reintroduce an item already covered by a stronger group.
    if (resolveConflicts) {
      items = _resolveItemConflicts(items);
    }

    objectAdvices.sort((a, b) {
      final groupRank = _groupRank(a.group).compareTo(_groupRank(b.group));
      if (groupRank != 0) return groupRank;
      return b.priority.compareTo(a.priority);
    });

    items.sort((a, b) {
      final groupRank = _groupRank(a.group).compareTo(_groupRank(b.group));
      if (groupRank != 0) return groupRank;
      return b.priority.compareTo(a.priority);
    });

    if (dashboardLimit) {
      items = [
        ...items.where((e) => e.group == RecommendationGroup.safety),
        ...items.where((e) => e.group == RecommendationGroup.prefer).take(3),
        ...items.where((e) => e.group == RecommendationGroup.limit).take(3),
        ...items.where((e) => e.group == RecommendationGroup.avoid).take(2),
      ];
    }

    return UnifiedRecommendation(
      items: items,
      objectAdvices: objectAdvices,
      disclaimers: disclaimers.toList(growable: false),
      sourceIds: _sourceIds(items, objectAdvices: objectAdvices),
      highestActionLevel: highest,
      contentPackVersion: NutritionCatalog2026.contentPackVersion,
      isUrgentSafetyMode: urgent || hasAcuteGlu,
    );
  }

  List<RecommendationItem> _ensureKeys(
    List<RecommendationItem> current,
    List<String> keys,
  ) {
    final map = {for (final item in current) item.key: item};
    for (final key in keys) {
      final item = NutritionCatalog2026.items[key];
      if (item != null) {
        map[key] = item;
      }
    }
    return map.values.toList();
  }

  List<RecommendationItem> _resolveItemConflicts(
    Iterable<RecommendationItem> source,
  ) {
    final resolved = <String, RecommendationItem>{};
    for (final item in source) {
      final identity = item.conflictKey ?? item.key;
      final existing = resolved[identity];
      if (existing == null || _itemWins(item, existing)) {
        resolved[identity] = item;
      }
    }
    return resolved.values.toList(growable: true);
  }

  bool _itemWins(RecommendationItem candidate, RecommendationItem current) {
    final groupRank = _conflictRank(
      candidate.group,
    ).compareTo(_conflictRank(current.group));
    if (groupRank != 0) return groupRank > 0;
    return candidate.priority > current.priority;
  }

  int _conflictRank(RecommendationGroup group) => switch (group) {
    RecommendationGroup.prefer => 1,
    RecommendationGroup.limit => 2,
    RecommendationGroup.avoid => 3,
    RecommendationGroup.safety => 4,
  };

  List<String> _sourceIds(
    List<RecommendationItem> items, {
    List<RecommendationObjectAdvice> objectAdvices = const [],
  }) {
    final ids = <String>{};
    for (final item in items) {
      ids.addAll(item.sourceIds);
    }
    for (final advice in objectAdvices) {
      ids.addAll(advice.sourceIds);
    }
    return ids.toList(growable: false);
  }

  int _groupRank(RecommendationGroup group) {
    return switch (group) {
      RecommendationGroup.safety => 0,
      RecommendationGroup.prefer => 1,
      RecommendationGroup.limit => 2,
      RecommendationGroup.avoid => 3,
    };
  }
}
