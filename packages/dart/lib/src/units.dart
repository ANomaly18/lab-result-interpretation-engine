enum Unit {
  mgDl,
  mmolL,
  umolL,
  gDl,
  gL,
  mmHg,
  cm,
  kg,
  kgPerM2;

  String get storageValue => name;

  static Unit fromStorage(String value) {
    return Unit.values.firstWhere(
      (item) => item.name == value,
      orElse: () => throw ArgumentError.value(value, 'unit'),
    );
  }
}

class Quantity {
  const Quantity(this.value, this.unit);

  final double value;
  final Unit unit;

  Quantity copyWith({double? value, Unit? unit}) {
    return Quantity(value ?? this.value, unit ?? this.unit);
  }

  @override
  bool operator ==(Object other) {
    return other is Quantity && other.value == value && other.unit == unit;
  }

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'Quantity($value, $unit)';
}
