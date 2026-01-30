import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../quiz/data/models/leaderboard_entry.dart';
import '../../quiz/data/quiz_repository.dart';
import 'leaderboard_state.dart';

class LeaderboardCubit extends Cubit<LeaderboardState> {
  final QuizRepository _repository;
  StreamSubscription? _subscription;

  LeaderboardCubit(this._repository) : super(LeaderboardState.initial()) {
    _subscription = _repository.messages.listen(_handleMessage);
  }

  void _handleMessage(Map<String, dynamic> message) {
    final type = message['type'] as String? ?? '';

    if (type == 'leaderboard') {
      final entries = _parseLeaderboard(message['leaderboard']);
      emit(state.copyWith(entries: entries));
      return;
    }

    if (type == 'answer_ack') {
      final score = (message['score'] as num?)?.toInt() ?? state.score;
      emit(state.copyWith(score: score));
      return;
    }
  }

  List<LeaderboardEntry> _parseLeaderboard(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(LeaderboardEntry.fromJson)
          .toList();
    }
    return const [];
  }

  void reset() {
    emit(LeaderboardState.initial());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
