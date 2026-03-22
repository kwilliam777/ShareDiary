class DiaryEntry {
  final String? id;
  final String userId;
  final String content;
  final String? imageUrl;
  final String? mood;
  final bool isShared;
  final DateTime? createdAt;

  DiaryEntry({
    this.id,
    required this.userId,
    required this.content,
    this.imageUrl,
    this.mood,
    this.isShared = false,
    this.createdAt,
  });

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      imageUrl: json['image_url'] as String?,
      mood: json['mood'] as String?,
      isShared: json['is_shared'] as bool? ?? false,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'user_id': userId,
      'content': content,
      'is_shared': isShared,
    };
    if (id != null) map['id'] = id;
    if (imageUrl != null) map['image_url'] = imageUrl;
    if (mood != null) map['mood'] = mood;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
