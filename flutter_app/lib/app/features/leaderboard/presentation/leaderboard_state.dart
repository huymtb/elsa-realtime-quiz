import 'package:equatable/equatable.dart';

import '../../quiz/data/models/leaderboard_entry.dart';

class LeaderboardState extends Equatable {
  final List<LeaderboardEntry> entries;
  final int score;

  const LeaderboardState({
    required this.entries,
    required this.score,
  });

  LeaderboardState copyWith({
    List<LeaderboardEntry>? entries,
    int? score,
  }) {
    return LeaderboardState(
      entries: entries ?? this.entries,
      score: score ?? this.score,
    );
  }

  @override
  List<Object?> get props => [entries, score];

  factory LeaderboardState.initial() {
    return const LeaderboardState(entries: [], score: 0);
  }
}
