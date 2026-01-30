import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class QuizSocketClient {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get messages => _controller.stream;

  Future<void> connect(String url) async {
    _channel = WebSocketChannel.connect(Uri.parse(url));
    _subscription = _channel!.stream.listen(
      (event) {
        try {
          final decoded = jsonDecode(event as String) as Map<String, dynamic>;
          _controller.add(decoded);
        } catch (_) {
          _controller.add({'type': 'error', 'error': 'invalid_json'});
        }
      },
      onError: (_) {
        _controller.add({'type': 'error', 'error': 'socket_error'});
      },
      onDone: () {
        _controller.add({'type': 'disconnected'});
      },
    );
  }

  void send(Map<String, dynamic> payload) {
    _channel?.sink.add(jsonEncode(payload));
  }

  Future<void> close() async {
    await _subscription?.cancel();
    await _channel?.sink.close();
    await _controller.close();
  }
}
