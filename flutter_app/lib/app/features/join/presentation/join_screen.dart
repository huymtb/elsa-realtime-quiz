import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../quiz/presentation/quiz_cubit.dart';
import 'join_cubit.dart';
import 'join_state.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final TextEditingController _serverController;
  final _quizController = TextEditingController(text: 'quiz-1');
  final _userController = TextEditingController(text: 'u1');
  final _nameController = TextEditingController(text: 'Ava');

  @override
  void initState() {
    super.initState();
    _serverController = TextEditingController(
      text: context.read<JoinCubit>().state.serverUrl,
    );
  }

  @override
  void dispose() {
    _serverController.dispose();
    _quizController.dispose();
    _userController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _join() {
    final serverUrl = _serverController.text.trim();
    final quizId = _quizController.text.trim();
    final userId = _userController.text.trim();
    final name = _nameController.text.trim();

    context.read<QuizCubit>().setSession(quizId: quizId, userId: userId, name: name);
    context.read<JoinCubit>().join(
          serverUrl: serverUrl,
          quizId: quizId,
          userId: userId,
          name: name,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join Quiz')),
      body: BlocBuilder<JoinCubit, JoinState>(
        builder: (context, state) {
          final isLoading = state.status == JoinStatus.connecting;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _serverController,
                  decoration: const InputDecoration(
                    labelText: 'WebSocket Server URL',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _quizController,
                  decoration: const InputDecoration(labelText: 'Quiz ID'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _userController,
                  decoration: const InputDecoration(labelText: 'User ID'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 16),
                if (state.errorMessage != null)
                  Text(
                    'Error: ${state.errorMessage}',
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _join,
                    child: Text(isLoading ? 'Connecting...' : 'Join'),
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
