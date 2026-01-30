import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/app/features/leaderboard/presentation/leaderboard_cubit.dart';
import 'package:flutter_app/app/features/quiz/data/quiz_repository.dart';

import 'fake_quiz_socket_client.dart';

void main() {
  test('leaderboard updates entries on leaderboard message', () async {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = LeaderboardCubit(repo);

    client.emit({
      'type': 'leaderboard',
      'leaderboard': [
        {'userId': 'u1', 'name': 'Ava', 'score': 2},
        {'userId': 'u2', 'name': 'Ben', 'score': 1}
      ]
    });

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.entries.length, 2);
    expect(cubit.state.entries.first.name, 'Ava');
  });

  test('answer_ack updates score', () async {
    final client = FakeQuizSocketClient();
    final repo = QuizRepository(client);
    final cubit = LeaderboardCubit(repo);

    client.emit({'type': 'answer_ack', 'score': 3});

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.score, 3);
  });
}
