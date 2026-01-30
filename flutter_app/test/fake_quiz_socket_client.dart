import 'dart:async';

import 'package:flutter_app/app/features/quiz/data/quiz_socket_client.dart';

class FakeQuizSocketClient extends QuizSocketClient {
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  final sent = <Map<String, dynamic>>[];

  @override
  Stream<Map<String, dynamic>> get messages => _controller.stream;

  @override
  Future<void> connect(String url) async {
    return;
  }

  @override
  void send(Map<String, dynamic> payload) {
    sent.add(payload);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }

  void emit(Map<String, dynamic> payload) {
    _controller.add(payload);
  }
}
