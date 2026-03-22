class Reaction {
  final String? id;
  final String diaryId;
  final String userId;
  final String type; // 'empathize', 'hug'
  final DateTime? createdAt;

  Reaction({
    this.id,
    required this.diaryId,
    required this.userId,
    required this.type,
    this.createdAt,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      id: json['id'] as String?,
      diaryId: json['diary_id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'diary_id': diaryId,
      'user_id': userId,
      'type': type,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
