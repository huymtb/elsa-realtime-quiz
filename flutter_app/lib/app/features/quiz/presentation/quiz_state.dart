import 'package:equatable/equatable.dart';

import '../data/models/leaderboard_entry.dart';
import '../domain/entities/quiz_question.dart';

enum QuizStatus {
  idle,
  inQuiz,
  completed,
}

class QuizState extends Equatable {
  final QuizStatus status;
  final String serverUrl;
  final String quizId;
  final String userId;
  final String name;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final List<LeaderboardEntry> leaderboard;
  final int score;
  final String? errorMessage;

  const QuizState({
    required this.status,
    required this.serverUrl,
    required this.quizId,
    required this.userId,
    required this.name,
    required this.questions,
    required this.currentIndex,
    required this.leaderboard,
    required this.score,
    required this.errorMessage,
  });

  QuizQuestion? get currentQuestion =>
      currentIndex >= 0 && currentIndex < questions.length
          ? questions[currentIndex]
          : null;

  QuizState copyWith({
    QuizStatus? status,
    String? serverUrl,
    String? quizId,
    String? userId,
    String? name,
    List<QuizQuestion>? questions,
    int? currentIndex,
    List<LeaderboardEntry>? leaderboard,
    int? score,
    String? errorMessage,
  }) {
    return QuizState(
      status: status ?? this.status,
      serverUrl: serverUrl ?? this.serverUrl,
      quizId: quizId ?? this.quizId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      leaderboard: leaderboard ?? this.leaderboard,
      score: score ?? this.score,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        serverUrl,
        quizId,
        userId,
        name,
        questions,
        currentIndex,
        leaderboard,
        score,
        errorMessage,
      ];

  factory QuizState.initial() {
    return QuizState(
      status: QuizStatus.idle,
      serverUrl: 'ws://localhost:8080',
      quizId: '',
      userId: '',
      name: '',
      questions: const [],
      currentIndex: 0,
      leaderboard: const [],
      score: 0,
      errorMessage: null,
    );
  }
}
