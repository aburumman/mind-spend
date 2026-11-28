/// Tracks forgiving check-in streaks, monthly splurge passes, cumulative
/// rescued dollars, and the v2.5 3-Day "$100 Rescue" activation quest.
class UserHabitState {
  const UserHabitState({
    this.checkInStreakDays = 0,
    this.longestCheckInStreak = 0,
    this.lastCheckInDate,
    this.noSpendDaysTotal = 0,
    this.splurgePassesUsedThisMonth = 0,
    this.splurgePassMonthKey = '',
    this.totalRescuedCents = 0,
    this.totalItemsResisted = 0,
    this.freshSlateCount = 0,
    this.questVaultParked = false,
    this.questCheckInDone = false,
    this.questWidgetOrBuddyDone = false,
  });

  final int checkInStreakDays;
  final int longestCheckInStreak;

  /// Normalized date-only (midnight) of the most recent evening check-in.
  final DateTime? lastCheckInDate;

  final int noSpendDaysTotal;
  final int splurgePassesUsedThisMonth;

  /// Format: `YYYY-MM`, used to auto-reset monthly Splurge Passes.
  final String splurgePassMonthKey;

  final int totalRescuedCents;
  final int totalItemsResisted;

  /// Count of zero-shame 72-hour Fresh-Slate recoveries used.
  final int freshSlateCount;

  // v2.5 3-Day "$100 Rescue" Quest milestones (endowed progress loop).
  final bool questVaultParked;
  final bool questCheckInDone;
  final bool questWidgetOrBuddyDone;

  int get questCompletedSteps =>
      (questVaultParked ? 1 : 0) +
      (questCheckInDone ? 1 : 0) +
      (questWidgetOrBuddyDone ? 1 : 0);

  double get questProgress => questCompletedSteps / 3.0;

  bool get isQuestComplete => questCompletedSteps == 3;

  UserHabitState copyWith({
    int? checkInStreakDays,
    int? longestCheckInStreak,
    DateTime? lastCheckInDate,
    bool clearLastCheckInDate = false,
    int? noSpendDaysTotal,
    int? splurgePassesUsedThisMonth,
    String? splurgePassMonthKey,
    int? totalRescuedCents,
    int? totalItemsResisted,
    int? freshSlateCount,
    bool? questVaultParked,
    bool? questCheckInDone,
    bool? questWidgetOrBuddyDone,
  }) {
    return UserHabitState(
      checkInStreakDays: checkInStreakDays ?? this.checkInStreakDays,
      longestCheckInStreak: longestCheckInStreak ?? this.longestCheckInStreak,
      lastCheckInDate: clearLastCheckInDate
          ? null
          : (lastCheckInDate ?? this.lastCheckInDate),
      noSpendDaysTotal: noSpendDaysTotal ?? this.noSpendDaysTotal,
      splurgePassesUsedThisMonth:
          splurgePassesUsedThisMonth ?? this.splurgePassesUsedThisMonth,
      splurgePassMonthKey: splurgePassMonthKey ?? this.splurgePassMonthKey,
      totalRescuedCents: totalRescuedCents ?? this.totalRescuedCents,
      totalItemsResisted: totalItemsResisted ?? this.totalItemsResisted,
      freshSlateCount: freshSlateCount ?? this.freshSlateCount,
      questVaultParked: questVaultParked ?? this.questVaultParked,
      questCheckInDone: questCheckInDone ?? this.questCheckInDone,
      questWidgetOrBuddyDone:
          questWidgetOrBuddyDone ?? this.questWidgetOrBuddyDone,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'checkInStreakDays': checkInStreakDays,
    'longestCheckInStreak': longestCheckInStreak,
    'lastCheckInDate': lastCheckInDate?.toIso8601String(),
    'noSpendDaysTotal': noSpendDaysTotal,
    'splurgePassesUsedThisMonth': splurgePassesUsedThisMonth,
    'splurgePassMonthKey': splurgePassMonthKey,
    'totalRescuedCents': totalRescuedCents,
    'totalItemsResisted': totalItemsResisted,
    'freshSlateCount': freshSlateCount,
    'questVaultParked': questVaultParked,
    'questCheckInDone': questCheckInDone,
    'questWidgetOrBuddyDone': questWidgetOrBuddyDone,
  };

  factory UserHabitState.fromJson(Map<String, Object?> json) {
    final lastDateRaw = json['lastCheckInDate'] as String?;
    return UserHabitState(
      checkInStreakDays: (json['checkInStreakDays'] as num?)?.toInt() ?? 0,
      longestCheckInStreak:
          (json['longestCheckInStreak'] as num?)?.toInt() ?? 0,
      lastCheckInDate: lastDateRaw != null ? DateTime.parse(lastDateRaw) : null,
      noSpendDaysTotal: (json['noSpendDaysTotal'] as num?)?.toInt() ?? 0,
      splurgePassesUsedThisMonth:
          (json['splurgePassesUsedThisMonth'] as num?)?.toInt() ?? 0,
      splurgePassMonthKey: json['splurgePassMonthKey'] as String? ?? '',
      totalRescuedCents: (json['totalRescuedCents'] as num?)?.toInt() ?? 0,
      totalItemsResisted: (json['totalItemsResisted'] as num?)?.toInt() ?? 0,
      freshSlateCount: (json['freshSlateCount'] as num?)?.toInt() ?? 0,
      questVaultParked: json['questVaultParked'] as bool? ?? false,
      questCheckInDone: json['questCheckInDone'] as bool? ?? false,
      questWidgetOrBuddyDone: json['questWidgetOrBuddyDone'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserHabitState &&
          runtimeType == other.runtimeType &&
          checkInStreakDays == other.checkInStreakDays &&
          longestCheckInStreak == other.longestCheckInStreak &&
          lastCheckInDate == other.lastCheckInDate &&
          noSpendDaysTotal == other.noSpendDaysTotal &&
          splurgePassesUsedThisMonth == other.splurgePassesUsedThisMonth &&
          splurgePassMonthKey == other.splurgePassMonthKey &&
          totalRescuedCents == other.totalRescuedCents &&
          totalItemsResisted == other.totalItemsResisted &&
          freshSlateCount == other.freshSlateCount &&
          questVaultParked == other.questVaultParked &&
          questCheckInDone == other.questCheckInDone &&
          questWidgetOrBuddyDone == other.questWidgetOrBuddyDone;

  @override
  int get hashCode => Object.hash(
    checkInStreakDays,
    longestCheckInStreak,
    lastCheckInDate,
    noSpendDaysTotal,
    splurgePassesUsedThisMonth,
    splurgePassMonthKey,
    totalRescuedCents,
    totalItemsResisted,
    freshSlateCount,
    questVaultParked,
    questCheckInDone,
    questWidgetOrBuddyDone,
  );
}
