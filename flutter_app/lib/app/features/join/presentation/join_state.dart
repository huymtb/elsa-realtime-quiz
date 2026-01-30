import 'package:equatable/equatable.dart';

enum JoinStatus {
  idle,
  connecting,
  joined,
  error,
}

class JoinState extends Equatable {
  final JoinStatus status;
  final String serverUrl;
  final String quizId;
  final String userId;
  final String name;
  final String? errorMessage;

  const JoinState({
    required this.status,
    required this.serverUrl,
    required this.quizId,
    required this.userId,
    required this.name,
    required this.errorMessage,
  });

  JoinState copyWith({
    JoinStatus? status,
    String? serverUrl,
    String? quizId,
    String? userId,
    String? name,
    String? errorMessage,
  }) {
    return JoinState(
      status: status ?? this.status,
      serverUrl: serverUrl ?? this.serverUrl,
      quizId: quizId ?? this.quizId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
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
        errorMessage,
      ];

  factory JoinState.initial() {
    return const JoinState(
      status: JoinStatus.idle,
      serverUrl: 'ws://localhost:8080',
      quizId: '',
      userId: '',
      name: '',
      errorMessage: null,
    );
  }
}
