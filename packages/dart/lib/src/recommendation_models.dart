import 'interpretation_enums.dart';

enum RecommendationGroup {
  prefer,
  limit,
  avoid,
  safety;

  String get storageValue => name;
}

/// A concrete food, drink, or product shown in the object recommendation
/// carousel. The asset and copy keys are bundled so snapshots remain
/// deterministic when a newer content pack is installed.
class NutritionObject {
  const NutritionObject({
    required this.id,
    required this.nameKey,
    required String imageAsset,
    required this.imageAltKey,
  }) : _imageAsset = imageAsset;

  final String id;
  final String nameKey;
  final String _imageAsset;
  String get imageAsset => _imageAsset.replaceFirst(
    'assets/images/recommendations/',
    'assets/recommendations/',
  );
  final String imageAltKey;
}

class RecommendationObjectAdvice {
  const RecommendationObjectAdvice({
    required this.key,
    required this.objectId,
    required this.nameKey,
    required this.imageAsset,
    required this.imageAltKey,
    required this.group,
    required this.priority,
    required this.reasonKey,
    required this.sourceIds,
    this.conflictKey,
    this.tags = const [],
    this.safetyFlags = const [],
  });

  final String key;
  final String objectId;
  final String nameKey;
  final String imageAsset;
  final String imageAltKey;
  final RecommendationGroup group;
  final int priority;
  final String reasonKey;
  final List<String> sourceIds;

  /// Stable semantic identity used when the same object is emitted by
  /// different parameters with different guidance groups.
  final String? conflictKey;
  final List<String> tags;
  final List<String> safetyFlags;

  Map<String, Object?> toJson() => {
    'key': key,
    'objectId': objectId,
    'nameKey': nameKey,
    'imageAsset': imageAsset,
    'imageAltKey': imageAltKey,
    'group': group.storageValue,
    'priority': priority,
    'reasonKey': reasonKey,
    'sourceIds': sourceIds,
    'conflictKey': conflictKey,
    'tags': tags,
    'safetyFlags': safetyFlags,
  };

  RecommendationObjectAdvice copyWith({int? priority, String? conflictKey}) {
    return RecommendationObjectAdvice(
      key: key,
      objectId: objectId,
      nameKey: nameKey,
      imageAsset: imageAsset,
      imageAltKey: imageAltKey,
      group: group,
      priority: priority ?? this.priority,
      reasonKey: reasonKey,
      sourceIds: sourceIds,
      conflictKey: conflictKey ?? this.conflictKey,
      tags: tags,
      safetyFlags: safetyFlags,
    );
  }
}

class RecommendationItem {
  const RecommendationItem({
    required this.key,
    required this.group,
    required this.priority,
    required this.titleKey,
    required this.bodyKey,
    required this.sourceIds,
    this.conflictKey,
    this.tags = const [],
    this.safetyFlags = const [],
    this.contraindicationTags = const [],
  });

  final String key;
  final RecommendationGroup group;
  final int priority;
  final String titleKey;
  final String bodyKey;
  final List<String> sourceIds;

  /// Stable semantic identity used to resolve contradictory text guidance.
  final String? conflictKey;
  final List<String> tags;
  final List<String> safetyFlags;
  final List<String> contraindicationTags;

  Map<String, Object?> toJson() => {
    'key': key,
    'group': group.storageValue,
    'priority': priority,
    'titleKey': titleKey,
    'bodyKey': bodyKey,
    'sourceIds': sourceIds,
    'conflictKey': conflictKey,
    'tags': tags,
    'safetyFlags': safetyFlags,
  };
}

class RecommendationPackage {
  const RecommendationPackage({
    required this.id,
    required this.items,
    this.disclaimers = const [],
  });

  final String id;
  final List<RecommendationItem> items;
  final List<String> disclaimers;
}

class UnifiedRecommendation {
  const UnifiedRecommendation({
    required this.items,
    this.objectAdvices = const [],
    required this.disclaimers,
    required this.sourceIds,
    required this.highestActionLevel,
    required this.contentPackVersion,
    this.isUrgentSafetyMode = false,
  });

  final List<RecommendationItem> items;
  final List<RecommendationObjectAdvice> objectAdvices;
  final List<String> disclaimers;
  final List<String> sourceIds;
  final ActionLevel highestActionLevel;
  final String contentPackVersion;
  final bool isUrgentSafetyMode;

  List<RecommendationItem> ofGroup(RecommendationGroup group) {
    return items.where((item) => item.group == group).toList();
  }

  List<RecommendationObjectAdvice> objectOfGroup(RecommendationGroup group) {
    return objectAdvices.where((item) => item.group == group).toList();
  }

  Map<String, Object?> toJson({bool dashboardLimit = false}) {
    var exportItems = items;
    if (dashboardLimit) {
      exportItems = [
        ...ofGroup(RecommendationGroup.safety),
        ...ofGroup(RecommendationGroup.prefer).take(3),
        ...ofGroup(RecommendationGroup.limit).take(3),
        ...ofGroup(RecommendationGroup.avoid).take(2),
      ];
    }
    return {
      'schemaVersion': 2,
      'contentPackVersion': contentPackVersion,
      'engine': 'recommendation-2026.2',
      'highestActionLevel': highestActionLevel.storageValue,
      'isUrgentSafetyMode': isUrgentSafetyMode,
      'disclaimers': disclaimers,
      'sourceIds': sourceIds,
      'items': exportItems.map((e) => e.toJson()).toList(),
      'objectAdvices': objectAdvices.map((e) => e.toJson()).toList(),
    };
  }
}

class InterpretationRecommendationInput {
  const InterpretationRecommendationInput({
    required this.packageIds,
    required this.actionLevel,
    required this.status,
    required this.metric,
    this.outOfSupportedAgeRange = false,
  });

  final List<String> packageIds;
  final ActionLevel actionLevel;
  final InterpretationStatus status;
  final String metric;
  final bool outOfSupportedAgeRange;
}
