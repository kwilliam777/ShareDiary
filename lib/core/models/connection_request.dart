class ConnectionRequest {
  final String? id;
  final String senderId;
  final String receiverId;
  final String sourceDiaryId;
  final String message;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime? createdAt;
  
  // Optional relations fetched lazily
  final dynamic senderProfile;

  ConnectionRequest({
    this.id,
    required this.senderId,
    required this.receiverId,
    required this.sourceDiaryId,
    required this.message,
    this.status = 'pending',
    this.createdAt,
    this.senderProfile,
  });

  factory ConnectionRequest.fromJson(Map<String, dynamic> json) {
    return ConnectionRequest(
      id: json['id'] as String?,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      sourceDiaryId: json['source_diary_id'] as String,
      message: json['message'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      senderProfile: json['profiles'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'sender_id': senderId,
      'receiver_id': receiverId,
      'source_diary_id': sourceDiaryId,
      'message': message,
      'status': status,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
