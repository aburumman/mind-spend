/// Behavioral classification of a logged expense.
enum SpendIntent { need, want }

/// Emotional or situational context behind a purchase or temptation.
enum EmotionalTrigger {
  none('No trigger'),
  boredom('Boredom'),
  stress('Stress'),
  social('Social'),
  lateNightScroll('Late-Night Scroll'),
  saleFomo('Sale FOMO'),
  convenience('Convenience'),
  celebration('Celebration');

  const EmotionalTrigger(this.displayLabel);

  /// Human-readable label safe for UI display and screen readers.
  final String displayLabel;
}

/// How the transaction was captured (tracks zero-friction capture adoption).
enum CaptureSource { quickChip, manual, widget, vaultBought, walletAutomation }

/// Immutable financial transaction logged by the user.
class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.intent,
    required this.timestamp,
    this.trigger = EmotionalTrigger.none,
    this.source = CaptureSource.quickChip,
    this.isSplurgePassCovered = false,
  });

  final String id;
  final String title;
  final int amountCents;
  final SpendIntent intent;
  final EmotionalTrigger trigger;
  final CaptureSource source;
  final DateTime timestamp;

  /// When true, this purchase was covered by a Monthly Splurge Pass and does
  /// not penalize Daily Safe-to-Spend or trigger Auto-Smoothing.
  final bool isSplurgePassCovered;

  TransactionItem copyWith({
    String? id,
    String? title,
    int? amountCents,
    SpendIntent? intent,
    EmotionalTrigger? trigger,
    CaptureSource? source,
    DateTime? timestamp,
    bool? isSplurgePassCovered,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      intent: intent ?? this.intent,
      trigger: trigger ?? this.trigger,
      source: source ?? this.source,
      timestamp: timestamp ?? this.timestamp,
      isSplurgePassCovered: isSplurgePassCovered ?? this.isSplurgePassCovered,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'amountCents': amountCents,
    'intent': intent.name,
    'trigger': trigger.name,
    'source': source.name,
    'timestamp': timestamp.toIso8601String(),
    'isSplurgePassCovered': isSplurgePassCovered,
  };

  factory TransactionItem.fromJson(Map<String, Object?> json) {
    return TransactionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      amountCents: (json['amountCents'] as num).toInt(),
      intent: SpendIntent.values.byName(
        json['intent'] as String? ?? SpendIntent.want.name,
      ),
      trigger: EmotionalTrigger.values.byName(
        json['trigger'] as String? ?? EmotionalTrigger.none.name,
      ),
      source: CaptureSource.values.byName(
        json['source'] as String? ?? CaptureSource.manual.name,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isSplurgePassCovered: json['isSplurgePassCovered'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          amountCents == other.amountCents &&
          intent == other.intent &&
          trigger == other.trigger &&
          source == other.source &&
          timestamp == other.timestamp &&
          isSplurgePassCovered == other.isSplurgePassCovered;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amountCents,
    intent,
    trigger,
    source,
    timestamp,
    isSplurgePassCovered,
  );
}
