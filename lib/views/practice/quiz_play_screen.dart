import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_card.dart';

class QuizPlayScreen extends StatelessWidget {
  const QuizPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final q = quiz.currentQuestion;

    if (quiz.isQuizFinished || q == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Summary')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.stars, size: 80, color: AppTheme.accentAmber),
                const SizedBox(height: 16),
                const Text('Quiz Completed!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Score: ${quiz.score} / ${quiz.questions.length}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 4),
                Text('Earned +${quiz.score * 20} XP Points', style: const TextStyle(fontSize: 14, color: AppTheme.accentAmber, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          quiz.startQuiz(quiz.selectedCategory);
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry Quiz'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.read<UserProvider>().addXp(quiz.score * 20);
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Done & Save XP'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${quiz.selectedCategory} Quiz'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: Colors.red),
                    const SizedBox(width: 4),
                    Text('${quiz.secondsRemaining}s', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Question Progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Question ${quiz.currentQuestionIndex + 1} of ${quiz.questions.length}', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text('Difficulty: ${q.difficulty}', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),

              // Question Text Card
              CustomCard(
                child: Text(
                  q.questionText,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.4),
                ),
              ),
              const SizedBox(height: 20),

              // Options List
              Expanded(
                child: ListView.builder(
                  itemCount: q.options.length,
                  itemBuilder: (context, idx) {
                    final optionText = q.options[idx];
                    final isSelected = quiz.selectedAnswerIndex == idx;
                    final isCorrect = idx == q.correctIndex;

                    Color cardBorderColor = Colors.grey.shade300;
                    Color cardBgColor = Theme.of(context).cardColor;

                    if (quiz.selectedAnswerIndex != null) {
                      if (isCorrect) {
                        cardBorderColor = Colors.green;
                        cardBgColor = Colors.green.shade50;
                      } else if (isSelected) {
                        cardBorderColor = Colors.red;
                        cardBgColor = Colors.red.shade50;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: CustomCard(
                        backgroundColor: cardBgColor,
                        border: Border.all(color: cardBorderColor, width: isSelected || (quiz.selectedAnswerIndex != null && isCorrect) ? 2 : 1),
                        onTap: () {
                          quiz.selectAnswer(idx);
                        },
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: cardBorderColor,
                              child: Text(
                                String.fromCharCode(65 + idx),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(optionText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Answer Explanation Box (Shown after selection)
              if (quiz.selectedAnswerIndex != null) ...[
                CustomCard(
                  backgroundColor: Colors.blue.shade50,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Explanation:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                      const SizedBox(height: 4),
                      Text(q.explanation, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final auth = context.read<AuthProvider>();
                      quiz.nextQuestion(auth.user?.uid);
                    },
                    child: Text(quiz.currentQuestionIndex < quiz.questions.length - 1 ? 'Next Question' : 'Finish Quiz'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
