class Report {
  final String? id;
  final String reporterId;
  final String reportedId;
  final String targetType; // 'diary', 'comment', 'profile'
  final String targetId;
  final String reason;
  final String status; // 'pending', 'reviewed', 'resolved'
  final DateTime? createdAt;

  Report({
    this.id,
    required this.reporterId,
    required this.reportedId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    this.status = 'pending',
    this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'] as String?,
      reporterId: json['reporter_id'] as String,
      reportedId: json['reported_id'] as String,
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as String,
      reason: json['reason'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'reporter_id': reporterId,
      'reported_id': reportedId,
      'target_type': targetType,
      'target_id': targetId,
      'reason': reason,
      'status': status,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    return map;
  }
}
