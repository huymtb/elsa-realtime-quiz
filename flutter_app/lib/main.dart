import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/features/join/presentation/join_cubit.dart';
import 'app/features/join/presentation/join_screen.dart';
import 'app/features/join/presentation/join_state.dart';
import 'app/features/leaderboard/presentation/leaderboard_cubit.dart';
import 'app/features/leaderboard/presentation/leaderboard_screen.dart';
import 'app/features/quiz/data/quiz_repository.dart';
import 'app/features/quiz/data/quiz_socket_client.dart';
import 'app/features/quiz/presentation/quiz_cubit.dart';
import 'app/features/quiz/presentation/quiz_screen.dart';
import 'app/features/quiz/presentation/quiz_state.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = QuizRepository(QuizSocketClient());
    return MaterialApp(
      title: 'Real-Time Quiz',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      home: RepositoryProvider.value(
        value: repository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => JoinCubit(repository)),
            BlocProvider(create: (_) => QuizCubit(repository)),
            BlocProvider(create: (_) => LeaderboardCubit(repository)),
          ],
          child: const QuizFlow(),
        ),
      ),
    );
  }
}

class QuizFlow extends StatelessWidget {
  const QuizFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JoinCubit, JoinState>(
      builder: (context, joinState) {
        return BlocBuilder<QuizCubit, QuizState>(
          builder: (context, quizState) {
            if (joinState.status != JoinStatus.joined) {
              return const JoinScreen();
            }
            if (quizState.status == QuizStatus.completed) {
              return const LeaderboardScreen();
            }
            return const QuizScreen();
          },
        );
      },
    );
  }
}
