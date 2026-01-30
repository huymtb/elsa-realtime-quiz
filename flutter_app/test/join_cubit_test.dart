import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/app/features/join/presentation/join_cubit.dart';
import 'package:flutter_app/app/features/join/presentation/join_state.dart';
import 'package:flutter_app/app/features/quiz/data/quiz_repository.dart';

import 'fake_quiz_socket_client.dart';

void main() {
  test('join sets state to joined on joined message', () async {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = JoinCubit(repo);

    await cubit.join(
      serverUrl: 'ws://localhost:8080',
      quizId: 'quiz-1',
      userId: 'u1',
      name: 'Ava',
    );

    expect(cubit.state.status, JoinStatus.connecting);

    client.emit({'type': 'joined'});

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, JoinStatus.joined);
  });

  test('join stores error message on error', () async {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = JoinCubit(repo);

    await cubit.join(
      serverUrl: 'ws://localhost:8080',
      quizId: 'quiz-1',
      userId: 'u1',
      name: 'Ava',
    );

    client.emit({'type': 'error', 'error': 'invalid_join'});

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, JoinStatus.error);
    expect(cubit.state.errorMessage, 'invalid_join');
  });
}
