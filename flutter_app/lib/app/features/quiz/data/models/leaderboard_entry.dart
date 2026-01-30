class LeaderboardEntry {
  final String userId;
  final String name;
  final int score;

  const LeaderboardEntry({
    required this.userId,
    required this.name,
    required this.score,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }
}
