/// Paired partner/accountability buddy for MindSpend Duo shared goals & votes.
class DuoPartnerProfile {
  const DuoPartnerProfile({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.pairedAt,
    this.partnerVotesCast = 0,
  });

  final String id;
  final String name;
  final String inviteCode;
  final DateTime pairedAt;
  final int partnerVotesCast;

  DuoPartnerProfile copyWith({
    String? id,
    String? name,
    String? inviteCode,
    DateTime? pairedAt,
    int? partnerVotesCast,
  }) {
    return DuoPartnerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      pairedAt: pairedAt ?? this.pairedAt,
      partnerVotesCast: partnerVotesCast ?? this.partnerVotesCast,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'inviteCode': inviteCode,
    'pairedAt': pairedAt.toIso8601String(),
    'partnerVotesCast': partnerVotesCast,
  };

  factory DuoPartnerProfile.fromJson(Map<String, Object?> json) {
    return DuoPartnerProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      inviteCode: json['inviteCode'] as String,
      pairedAt: DateTime.parse(json['pairedAt'] as String),
      partnerVotesCast: (json['partnerVotesCast'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DuoPartnerProfile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          inviteCode == other.inviteCode &&
          pairedAt == other.pairedAt &&
          partnerVotesCast == other.partnerVotesCast;

  @override
  int get hashCode =>
      Object.hash(id, name, inviteCode, pairedAt, partnerVotesCast);
}
