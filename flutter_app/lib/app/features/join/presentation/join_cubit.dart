import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../quiz/data/quiz_repository.dart';
import 'join_state.dart';

class JoinCubit extends Cubit<JoinState> {
  final QuizRepository _repository;
  StreamSubscription? _subscription;

  JoinCubit(this._repository) : super(JoinState.initial());

  Future<void> join({
    required String serverUrl,
    required String quizId,
    required String userId,
    required String name,
  }) async {
    emit(state.copyWith(
      status: JoinStatus.connecting,
      serverUrl: serverUrl,
      quizId: quizId,
      userId: userId,
      name: name,
      errorMessage: null,
    ));

    await _repository.connect(serverUrl);

    _subscription?.cancel();
    _subscription = _repository.messages.listen(_handleMessage);

    _repository.join(quizId: quizId, userId: userId, name: name);
  }

  void _handleMessage(Map<String, dynamic> message) {
    final type = message['type'] as String? ?? '';

    if (type == 'joined') {
      emit(state.copyWith(status: JoinStatus.joined));
      return;
    }

    if (type == 'error') {
      final detail = message['detail'] as String?;
      emit(state.copyWith(
        status: JoinStatus.error,
        errorMessage: detail ?? (message['error'] as String?),
      ));
      return;
    }

    if (type == 'disconnected') {
      emit(state.copyWith(status: JoinStatus.error, errorMessage: 'disconnected'));
      return;
    }
  }

  void reset() {
    emit(JoinState.initial());
  }

  @override
  Future<void> close() async {
    _subscription?.cancel();
    return super.close();
  }
}
