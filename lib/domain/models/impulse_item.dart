import 'transaction_item.dart';

/// Resolution lifecycle for a parked Cooling-Off Vault item.
enum VaultStatus { cooling, skippedAndSaved, boughtMindfully }

/// Social accountability vote submitted by a Vault Buddy.
enum BuddyVote { none, talkOutOfIt, worthIt }

/// Immutable item parked in the 24h/48h/72h Cooling-Off Vault.
class ImpulseItem {
  const ImpulseItem({
    required this.id,
    required this.title,
    required this.priceCents,
    required this.createdAt,
    this.cooldownHours = 24,
    this.trigger = EmotionalTrigger.lateNightScroll,
    this.status = VaultStatus.cooling,
    this.resolvedAt,
    this.sharedWithBuddy = false,
    this.buddyVote = BuddyVote.none,
    this.sourceUrl,
  });

  final String id;
  final String title;
  final int priceCents;
  final DateTime createdAt;
  final int cooldownHours;
  final EmotionalTrigger trigger;
  final VaultStatus status;
  final DateTime? resolvedAt;
  final bool sharedWithBuddy;
  final BuddyVote buddyVote;
  final String? sourceUrl;

  DateTime get expiresAt => createdAt.add(Duration(hours: cooldownHours));

  bool get isActive => status == VaultStatus.cooling;

  bool isReadyToResolve(DateTime now) => isActive && !now.isBefore(expiresAt);

  Duration remainingAt(DateTime now) {
    final diff = expiresAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  ImpulseItem copyWith({
    String? id,
    String? title,
    int? priceCents,
    DateTime? createdAt,
    int? cooldownHours,
    EmotionalTrigger? trigger,
    VaultStatus? status,
    DateTime? resolvedAt,
    bool? sharedWithBuddy,
    BuddyVote? buddyVote,
    String? sourceUrl,
  }) {
    return ImpulseItem(
      id: id ?? this.id,
      title: title ?? this.title,
      priceCents: priceCents ?? this.priceCents,
      createdAt: createdAt ?? this.createdAt,
      cooldownHours: cooldownHours ?? this.cooldownHours,
      trigger: trigger ?? this.trigger,
      status: status ?? this.status,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      sharedWithBuddy: sharedWithBuddy ?? this.sharedWithBuddy,
      buddyVote: buddyVote ?? this.buddyVote,
      sourceUrl: sourceUrl ?? this.sourceUrl,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'priceCents': priceCents,
    'createdAt': createdAt.toIso8601String(),
    'cooldownHours': cooldownHours,
    'trigger': trigger.name,
    'status': status.name,
    'resolvedAt': resolvedAt?.toIso8601String(),
    'sharedWithBuddy': sharedWithBuddy,
    'buddyVote': buddyVote.name,
    'sourceUrl': sourceUrl,
  };

  factory ImpulseItem.fromJson(Map<String, Object?> json) {
    final resolvedRaw = json['resolvedAt'] as String?;
    return ImpulseItem(
      id: json['id'] as String,
      title: json['title'] as String,
      priceCents: (json['priceCents'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      cooldownHours: (json['cooldownHours'] as num?)?.toInt() ?? 24,
      trigger: EmotionalTrigger.values.byName(
        json['trigger'] as String? ?? EmotionalTrigger.lateNightScroll.name,
      ),
      status: VaultStatus.values.byName(
        json['status'] as String? ?? VaultStatus.cooling.name,
      ),
      resolvedAt: resolvedRaw != null ? DateTime.parse(resolvedRaw) : null,
      sharedWithBuddy: json['sharedWithBuddy'] as bool? ?? false,
      buddyVote: BuddyVote.values.byName(
        json['buddyVote'] as String? ?? BuddyVote.none.name,
      ),
      sourceUrl: json['sourceUrl'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImpulseItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          priceCents == other.priceCents &&
          createdAt == other.createdAt &&
          cooldownHours == other.cooldownHours &&
          trigger == other.trigger &&
          status == other.status &&
          resolvedAt == other.resolvedAt &&
          sharedWithBuddy == other.sharedWithBuddy &&
          buddyVote == other.buddyVote &&
          sourceUrl == other.sourceUrl;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    priceCents,
    createdAt,
    cooldownHours,
    trigger,
    status,
    resolvedAt,
    sharedWithBuddy,
    buddyVote,
    sourceUrl,
  );
}
