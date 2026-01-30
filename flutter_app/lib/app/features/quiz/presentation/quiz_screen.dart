import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'quiz_cubit.dart';
import 'quiz_state.dart';
import '../../leaderboard/presentation/leaderboard_cubit.dart';
import '../../leaderboard/presentation/leaderboard_state.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: BlocBuilder<QuizCubit, QuizState>(
        builder: (context, state) {
          final question = state.currentQuestion;
          if (question == null) {
            return const Center(child: Text('No question available'));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Question ${state.currentIndex + 1} / ${state.questions.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ...List.generate(question.options.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<QuizCubit>().submitAnswer(index);
                        },
                        child: Text(question.options[index]),
                      ),
                    ),
                  );
                }),
                const Divider(height: 32),
                Text(
                  'Live Leaderboard',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: BlocBuilder<LeaderboardCubit, LeaderboardState>(
                    builder: (context, leaderboardState) {
                      return ListView.builder(
                        itemCount: leaderboardState.entries.length,
                        itemBuilder: (context, index) {
                          final entry = leaderboardState.entries[index];
                          return ListTile(
                            leading: Text('#${index + 1}'),
                            title: Text(entry.name),
                            trailing: Text(entry.score.toString()),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
