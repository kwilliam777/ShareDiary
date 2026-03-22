class Match {
  final String? id;
  final String user1Id;
  final String user2Id;
  final DateTime? createdAt;
  
  // Populated for Inbox UI
  final dynamic partnerProfile;

  Match({
    this.id,
    required this.user1Id,
    required this.user2Id,
    this.createdAt,
    this.partnerProfile,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] as String?,
      user1Id: json['user1_id'] as String,
      user2Id: json['user2_id'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      partnerProfile: json['profiles'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'user1_id': user1Id,
      'user2_id': user2Id,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
