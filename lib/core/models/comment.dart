class Comment {
  final String? id;
  final String diaryId;
  final String userId;
  final String content;
  final DateTime? createdAt;

  Comment({
    this.id,
    required this.diaryId,
    required this.userId,
    required this.content,
    this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as String?,
      diaryId: json['diary_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'diary_id': diaryId,
      'user_id': userId,
      'content': content,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
