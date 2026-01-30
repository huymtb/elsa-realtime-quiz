import 'dart:async';

import 'quiz_socket_client.dart';

class QuizRepository {
  final QuizSocketClient _client;

  QuizRepository(this._client);

  Stream<Map<String, dynamic>> get messages => _client.messages;

  Future<void> connect(String url) async {
    await _client.connect(url);
  }

  void join({
    required String quizId,
    required String userId,
    required String name,
  }) {
    _client.send({
      'type': 'join',
      'quizId': quizId,
      'userId': userId,
      'name': name,
    });
  }

  void answer({
    required String quizId,
    required String userId,
    required String questionId,
    required int choice,
  }) {
    _client.send({
      'type': 'answer',
      'quizId': quizId,
      'userId': userId,
      'questionId': questionId,
      'choice': choice,
    });
  }

  void leave() {
    _client.send({'type': 'leave'});
  }

  Future<void> dispose() async {
    await _client.close();
  }
}
