class ChatMessage {
  final String? id;
  final String roomId;
  final String senderId;
  final String content;
  final DateTime? createdAt;

  ChatMessage({
    this.id,
    required this.roomId,
    required this.senderId,
    required this.content,
    this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String?,
      roomId: json['room_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'room_id': roomId,
      'sender_id': senderId,
      'content': content,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
