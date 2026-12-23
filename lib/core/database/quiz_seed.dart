import '../../features/subjects/domain/quiz_model.dart';

class QuizSeed {
  final QuizQuestionType type;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizSeed({
    this.type = QuizQuestionType.multipleChoice,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

QuizSeed quizMc(
  String question,
  List<String> options,
  int correctIndex,
  String explanation,
) =>
    QuizSeed(
      type: QuizQuestionType.multipleChoice,
      question: question,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
    );

QuizSeed quizTf(
  String statement,
  bool isTrue,
  String explanation,
) =>
    QuizSeed(
      type: QuizQuestionType.trueFalse,
      question: 'Benar atau Salah: $statement',
      options: const ['Benar', 'Salah'],
      correctIndex: isTrue ? 0 : 1,
      explanation: explanation,
    );
