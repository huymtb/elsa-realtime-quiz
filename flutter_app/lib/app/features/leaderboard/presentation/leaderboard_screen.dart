import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../join/presentation/join_cubit.dart';
import '../../quiz/presentation/quiz_cubit.dart';
import 'leaderboard_cubit.dart';
import 'leaderboard_state.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: BlocBuilder<LeaderboardCubit, LeaderboardState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Final Score: ${state.score}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: state.entries.length,
                    itemBuilder: (context, index) {
                      final entry = state.entries[index];
                      return ListTile(
                        leading: Text('#${index + 1}'),
                        title: Text(entry.name),
                        trailing: Text(entry.score.toString()),
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<JoinCubit>().reset();
                      context.read<QuizCubit>().reset();
                      context.read<LeaderboardCubit>().reset();
                    },
                    child: const Text('Back to Join'),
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
