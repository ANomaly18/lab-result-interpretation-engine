enum InterpretationStatus {
  veryLow,
  low,
  normal,
  caution,
  high;

  String get storageValue => name;

  static InterpretationStatus fromStorage(String value) {
    return InterpretationStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'status'),
    );
  }
}

enum ActionLevel {
  selfCare,
  repeatOrConfirm,
  clinicalReview,
  urgentCare;

  String get storageValue => name;

  int get priority => switch (this) {
    ActionLevel.selfCare => 1,
    ActionLevel.repeatOrConfirm => 2,
    ActionLevel.clinicalReview => 3,
    ActionLevel.urgentCare => 4,
  };

  static ActionLevel fromStorage(String value) {
    return ActionLevel.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'actionLevel'),
    );
  }

  static ActionLevel highest(Iterable<ActionLevel> levels) {
    return levels.fold(
      ActionLevel.selfCare,
      (best, next) => next.priority > best.priority ? next : best,
    );
  }
}
