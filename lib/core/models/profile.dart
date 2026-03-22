class Profile {
  final String userId;
  final String pseudonym;
  final String? bio;
  final String? avatarUrl;
  final DateTime birthDate;
  final DateTime createdAt;

  Profile({
    required this.userId,
    required this.pseudonym,
    this.bio,
    this.avatarUrl,
    required this.birthDate,
    required this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      userId: json['user_id'] as String,
      pseudonym: json['pseudonym'] as String,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      birthDate: DateTime.parse(json['birth_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'pseudonym': pseudonym,
      if (bio != null) 'bio': bio,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'birth_date': birthDate.toIso8601String().split('T')[0],
    };
  }
}
