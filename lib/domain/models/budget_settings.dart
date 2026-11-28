/// Represents the user's personalized Dream Goal funded by rescued impulses.
class DreamGoal {
  const DreamGoal({
    required this.id,
    required this.title,
    required this.emoji,
    required this.targetAmountCents,
    this.savedAmountCents = 0,
  });

  final String id;
  final String title;
  final String emoji;
  final int targetAmountCents;
  final int savedAmountCents;

  /// Progress clamped to [0.0, 1.0].
  double get progress {
    if (targetAmountCents <= 0) return 0.0;
    return (savedAmountCents / targetAmountCents).clamp(0.0, 1.0);
  }

  /// Remaining cents needed to fully fund the goal.
  int get remainingCents =>
      (targetAmountCents - savedAmountCents).clamp(0, targetAmountCents);

  DreamGoal copyWith({
    String? id,
    String? title,
    String? emoji,
    int? targetAmountCents,
    int? savedAmountCents,
  }) {
    return DreamGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      targetAmountCents: targetAmountCents ?? this.targetAmountCents,
      savedAmountCents: savedAmountCents ?? this.savedAmountCents,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'emoji': emoji,
    'targetAmountCents': targetAmountCents,
    'savedAmountCents': savedAmountCents,
  };

  factory DreamGoal.fromJson(Map<String, Object?> json) {
    return DreamGoal(
      id: json['id'] as String? ?? 'default_goal',
      title: json['title'] as String? ?? 'Kyoto Trip',
      emoji: json['emoji'] as String? ?? '✈️',
      targetAmountCents: (json['targetAmountCents'] as num?)?.toInt() ?? 150000,
      savedAmountCents: (json['savedAmountCents'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DreamGoal &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          emoji == other.emoji &&
          targetAmountCents == other.targetAmountCents &&
          savedAmountCents == other.savedAmountCents;

  @override
  int get hashCode =>
      Object.hash(id, title, emoji, targetAmountCents, savedAmountCents);
}

/// Core daily allowance, smoothing, weekend buffer, and notification preferences.
class BudgetSettings {
  const BudgetSettings({
    required this.dailyTargetCents,
    required this.dreamGoal,
    this.weekendBufferEnabled = false,
    this.smoothingWindowDays = 10,
    this.monthlySplurgePassLimit = 2,
    this.windDownHour = 20,
    this.windDownMinute = 30,
    this.currencySymbol = r'$',
  });

  /// Default balanced preset ($50/day) for sub-90s guest onboarding.
  factory BudgetSettings.defaults() => const BudgetSettings(
    dailyTargetCents: 5000,
    dreamGoal: DreamGoal(
      id: 'kyoto_trip',
      title: 'Kyoto Trip',
      emoji: '✈️',
      targetAmountCents: 150000,
    ),
  );

  /// Baseline daily discretionary target in cents (e.g. 5000 == $50.00).
  final int dailyTargetCents;

  /// When enabled, Mon-Thu receive 0.85x and Fri-Sun receive 1.20x so the
  /// 7-day weekly total remains conserved (4*0.85 + 3*1.20 = 7.00).
  final bool weekendBufferEnabled;

  /// Max days over which an overspend is smoothly amortized.
  final int smoothingWindowDays;

  /// Guilt-free monthly splurge passes that exempt a spend from Safe-to-Spend.
  final int monthlySplurgePassLimit;

  /// Evening Wind-Down Check-In hour (24h clock, default 20 -> 8:30 PM).
  final int windDownHour;
  final int windDownMinute;

  final DreamGoal dreamGoal;
  final String currencySymbol;

  BudgetSettings copyWith({
    int? dailyTargetCents,
    bool? weekendBufferEnabled,
    int? smoothingWindowDays,
    int? monthlySplurgePassLimit,
    int? windDownHour,
    int? windDownMinute,
    DreamGoal? dreamGoal,
    String? currencySymbol,
  }) {
    return BudgetSettings(
      dailyTargetCents: dailyTargetCents ?? this.dailyTargetCents,
      weekendBufferEnabled: weekendBufferEnabled ?? this.weekendBufferEnabled,
      smoothingWindowDays: smoothingWindowDays ?? this.smoothingWindowDays,
      monthlySplurgePassLimit:
          monthlySplurgePassLimit ?? this.monthlySplurgePassLimit,
      windDownHour: windDownHour ?? this.windDownHour,
      windDownMinute: windDownMinute ?? this.windDownMinute,
      dreamGoal: dreamGoal ?? this.dreamGoal,
      currencySymbol: currencySymbol ?? this.currencySymbol,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'dailyTargetCents': dailyTargetCents,
    'weekendBufferEnabled': weekendBufferEnabled,
    'smoothingWindowDays': smoothingWindowDays,
    'monthlySplurgePassLimit': monthlySplurgePassLimit,
    'windDownHour': windDownHour,
    'windDownMinute': windDownMinute,
    'dreamGoal': dreamGoal.toJson(),
    'currencySymbol': currencySymbol,
  };

  factory BudgetSettings.fromJson(Map<String, Object?> json) {
    final rawGoal = json['dreamGoal'];
    return BudgetSettings(
      dailyTargetCents: (json['dailyTargetCents'] as num?)?.toInt() ?? 5000,
      weekendBufferEnabled: json['weekendBufferEnabled'] as bool? ?? false,
      smoothingWindowDays: (json['smoothingWindowDays'] as num?)?.toInt() ?? 10,
      monthlySplurgePassLimit:
          (json['monthlySplurgePassLimit'] as num?)?.toInt() ?? 2,
      windDownHour: (json['windDownHour'] as num?)?.toInt() ?? 20,
      windDownMinute: (json['windDownMinute'] as num?)?.toInt() ?? 30,
      dreamGoal: rawGoal is Map<String, Object?>
          ? DreamGoal.fromJson(rawGoal)
          : BudgetSettings.defaults().dreamGoal,
      currencySymbol: json['currencySymbol'] as String? ?? r'$',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetSettings &&
          runtimeType == other.runtimeType &&
          dailyTargetCents == other.dailyTargetCents &&
          weekendBufferEnabled == other.weekendBufferEnabled &&
          smoothingWindowDays == other.smoothingWindowDays &&
          monthlySplurgePassLimit == other.monthlySplurgePassLimit &&
          windDownHour == other.windDownHour &&
          windDownMinute == other.windDownMinute &&
          dreamGoal == other.dreamGoal &&
          currencySymbol == other.currencySymbol;

  @override
  int get hashCode => Object.hash(
    dailyTargetCents,
    weekendBufferEnabled,
    smoothingWindowDays,
    monthlySplurgePassLimit,
    windDownHour,
    windDownMinute,
    dreamGoal,
    currencySymbol,
  );
}
