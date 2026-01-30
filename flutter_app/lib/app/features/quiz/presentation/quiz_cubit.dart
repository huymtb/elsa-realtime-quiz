import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/quiz_repository.dart';
import '../domain/entities/quiz_question.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  final QuizRepository _repository;
  StreamSubscription? _subscription;

  QuizCubit(this._repository) : super(QuizState.initial()) {
    _subscription = _repository.messages.listen(_handleMessage);
  }

  void setSession({required String quizId, required String userId, required String name}) {
    emit(state.copyWith(quizId: quizId, userId: userId, name: name));
  }

  void _handleMessage(Map<String, dynamic> message) {
    final type = message['type'] as String? ?? '';

    if (type == 'joined') {
      emit(state.copyWith(status: QuizStatus.inQuiz));
      return;
    }

    if (type == 'quiz_init') {
      final questions = _parseQuestions(message['questions']);
      emit(state.copyWith(questions: questions, currentIndex: 0));
      return;
    }

    if (type == 'error' || type == 'disconnected') {
      return;
    }
  }

  List<QuizQuestion> _parseQuestions(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map((json) => QuizQuestion(
                id: json['id'] as String? ?? '',
                prompt: json['text'] as String? ?? '',
                options: (json['options'] as List<dynamic>? ?? [])
                    .map((option) => option.toString())
                    .toList(),
              ))
          .toList();
    }
    return const [];
  }

  void submitAnswer(int selectedIndex) {
    final question = state.currentQuestion;
    if (question == null) return;

    _repository.answer(
      quizId: state.quizId,
      userId: state.userId,
      questionId: question.id,
      choice: selectedIndex,
    );

    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      emit(state.copyWith(status: QuizStatus.completed, currentIndex: nextIndex));
    } else {
      emit(state.copyWith(currentIndex: nextIndex));
    }
  }

  void reset() {
    emit(QuizState.initial());
  }

  @override
  Future<void> close() async {
    _subscription?.cancel();
    return super.close();
  }

  /*
    AI_COLLABORATION_NOTE
    Tool: ChatGPT (Codex CLI)
    Task: Helped draft Cubit structure and mock question list.
    Verification: Manually checked state transitions for join -> quiz -> leaderboard
    and ensured server events map to UI updates without crashes.
  */
}
