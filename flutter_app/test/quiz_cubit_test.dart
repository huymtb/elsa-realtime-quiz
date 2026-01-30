import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/app/features/quiz/data/quiz_repository.dart';
import 'package:flutter_app/app/features/quiz/presentation/quiz_cubit.dart';
import 'package:flutter_app/app/features/quiz/presentation/quiz_state.dart';

import 'fake_quiz_socket_client.dart';

void main() {
  test('initial state starts with no questions', () {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = QuizCubit(repo);

    expect(cubit.state.questions.length, 0);
  });

  test('joined message transitions to inQuiz', () async {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = QuizCubit(repo);

    client.emit({
      'type': 'joined',
      'leaderboard': [
        {'userId': 'u1', 'name': 'Ava', 'score': 0}
      ]
    });

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, QuizStatus.inQuiz);
    expect(cubit.state.questions.length, 0);
  });

  test('quiz_init loads questions and submitAnswer advances', () async {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = QuizCubit(repo);

    cubit.setSession(quizId: 'quiz-1', userId: 'u1', name: 'Ava');

    client.emit({
      'type': 'quiz_init',
      'quizId': 'quiz-1',
      'questions': [
        {
          'id': 'quiz-1-q1',
          'text': 'Q1',
          'options': ['a', 'b', 'c', 'd']
        },
        {
          'id': 'quiz-1-q2',
          'text': 'Q2',
          'options': ['a', 'b', 'c', 'd']
        }
      ]
    });

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.questions.length, 2);

    client.emit({
      'type': 'joined',
      'leaderboard': [
        {'userId': 'u1', 'name': 'Ava', 'score': 0}
      ]
    });

    await Future<void>.delayed(Duration.zero);

    cubit.submitAnswer(1);
    expect(cubit.state.currentIndex, 1);
  });
}
