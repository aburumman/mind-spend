/// Billing frequency for a tracked recurring subscription.
enum RecurringCadence {
  weekly('Weekly'),
  monthly('Monthly'),
  yearly('Yearly');

  const RecurringCadence(this.displayLabel);
  final String displayLabel;
}

/// Immutable recurring charge tracked by MindSpend's Subscription Vampire Radar.
class RecurringSubscription {
  const RecurringSubscription({
    required this.id,
    required this.name,
    required this.amountCents,
    required this.cadence,
    required this.addedAt,
    this.category = 'Streaming',
    this.isActive = true,
    this.cancelledAt,
  });

  final String id;
  final String name;
  final int amountCents;
  final RecurringCadence cadence;
  final DateTime addedAt;
  final String category;
  final bool isActive;
  final DateTime? cancelledAt;

  /// Annualized cost in cents (weekly*52, monthly*12, yearly*1).
  int get annualizedCostCents => switch (cadence) {
    RecurringCadence.weekly => amountCents * 52,
    RecurringCadence.monthly => amountCents * 12,
    RecurringCadence.yearly => amountCents,
  };

  /// Approximate monthly cost equivalent in cents.
  int get monthlyEquivalentCents => (annualizedCostCents / 12).round();

  RecurringSubscription copyWith({
    String? id,
    String? name,
    int? amountCents,
    RecurringCadence? cadence,
    DateTime? addedAt,
    String? category,
    bool? isActive,
    DateTime? cancelledAt,
    bool clearCancelledAt = false,
  }) {
    return RecurringSubscription(
      id: id ?? this.id,
      name: name ?? this.name,
      amountCents: amountCents ?? this.amountCents,
      cadence: cadence ?? this.cadence,
      addedAt: addedAt ?? this.addedAt,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      cancelledAt: clearCancelledAt ? null : (cancelledAt ?? this.cancelledAt),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'amountCents': amountCents,
    'cadence': cadence.name,
    'addedAt': addedAt.toIso8601String(),
    'category': category,
    'isActive': isActive,
    'cancelledAt': cancelledAt?.toIso8601String(),
  };

  factory RecurringSubscription.fromJson(Map<String, Object?> json) {
    final cancelledRaw = json['cancelledAt'] as String?;
    return RecurringSubscription(
      id: json['id'] as String,
      name: json['name'] as String,
      amountCents: (json['amountCents'] as num).toInt(),
      cadence: RecurringCadence.values.byName(
        json['cadence'] as String? ?? RecurringCadence.monthly.name,
      ),
      addedAt: DateTime.parse(json['addedAt'] as String),
      category: json['category'] as String? ?? 'Streaming',
      isActive: json['isActive'] as bool? ?? true,
      cancelledAt: cancelledRaw != null ? DateTime.parse(cancelledRaw) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecurringSubscription &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          amountCents == other.amountCents &&
          cadence == other.cadence &&
          addedAt == other.addedAt &&
          category == other.category &&
          isActive == other.isActive &&
          cancelledAt == other.cancelledAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    amountCents,
    cadence,
    addedAt,
    category,
    isActive,
    cancelledAt,
  );
}
