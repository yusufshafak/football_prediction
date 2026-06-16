class Profile {
  final String id;
  final String? username;
  final String? avatarUrl;
  final int totalPoints;
  final String rank;
  final DateTime updatedAt;

  Profile({
    required this.id,
    this.username,
    this.avatarUrl,
    required this.totalPoints,
    required this.rank,
    required this.updatedAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'],
      username: json['username'],
      avatarUrl: json['avatar_url'],
      totalPoints: json['total_points'] ?? 0,
      rank: json['rank'] ?? 'Çaylak',
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
