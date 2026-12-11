import 'package:cloud_functions/cloud_functions.dart';

class AiFlashcardSuggestion {
  const AiFlashcardSuggestion({required this.question, required this.answer});

  final String question;
  final String answer;
}

class AiQuizQuestion {
  const AiQuizQuestion({
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;
}

class AiStudyService {
  AiStudyService(this._functions);

  final FirebaseFunctions _functions;

  Future<String> ask({
    required String subjectId,
    required String question,
    required String languageCode,
    String? materialId,
    List<Map<String, String>> history = const [],
  }) async {
    final response = await _invoke({
      'action': 'chat',
      'subjectId': subjectId,
      'prompt': question,
      'languageCode': languageCode,
      'materialId': ?materialId,
      if (history.isNotEmpty) 'history': history,
    });
    return _requiredString(response, 'text');
  }

  Future<String> summarizeMaterial({
    required String subjectId,
    required String materialId,
    required String languageCode,
  }) async {
    final response = await _invoke({
      'action': 'summarizeMaterial',
      'subjectId': subjectId,
      'materialId': materialId,
      'languageCode': languageCode,
    });
    return _requiredString(response, 'text');
  }

  Future<List<AiFlashcardSuggestion>> generateFlashcards({
    required String subjectId,
    required String materialId,
    required String languageCode,
  }) async {
    final response = await _invoke({
      'action': 'generateFlashcards',
      'subjectId': subjectId,
      'materialId': materialId,
      'languageCode': languageCode,
    });
    final rawCards = response['flashcards'];
    if (rawCards is! List) {
      throw const FormatException('The assistant returned invalid flashcards.');
    }
    return rawCards.map((rawCard) {
      if (rawCard is! Map ||
          rawCard['question'] is! String ||
          rawCard['answer'] is! String) {
        throw const FormatException(
          'The assistant returned an invalid flashcard.',
        );
      }
      return AiFlashcardSuggestion(
        question: rawCard['question'] as String,
        answer: rawCard['answer'] as String,
      );
    }).toList(growable: false);
  }

  Future<List<AiQuizQuestion>> generateQuiz({
    required String subjectId,
    required String materialId,
    required String languageCode,
  }) async {
    final response = await _invoke({
      'action': 'generateQuiz',
      'subjectId': subjectId,
      'materialId': materialId,
      'languageCode': languageCode,
    });
    final rawQuestions = response['questions'];
    if (rawQuestions is! List) {
      throw const FormatException('The assistant returned an invalid quiz.');
    }
    return rawQuestions.map((rawQuestion) {
      if (rawQuestion is! Map ||
          rawQuestion['question'] is! String ||
          rawQuestion['options'] is! List ||
          rawQuestion['correctOptionIndex'] is! int ||
          rawQuestion['explanation'] is! String) {
        throw const FormatException('The assistant returned an invalid quiz.');
      }
      final options = (rawQuestion['options'] as List);
      if (options.length != 4 || options.any((option) => option is! String)) {
        throw const FormatException('The assistant returned an invalid quiz.');
      }
      final correctIndex = rawQuestion['correctOptionIndex'] as int;
      if (correctIndex < 0 || correctIndex > 3) {
        throw const FormatException('The assistant returned an invalid quiz.');
      }
      return AiQuizQuestion(
        question: rawQuestion['question'] as String,
        options: options.cast<String>(),
        correctOptionIndex: correctIndex,
        explanation: rawQuestion['explanation'] as String,
      );
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> _invoke(Map<String, Object?> data) async {
    final callable = _functions.httpsCallable(
      'educationalAssistant',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 120)),
    );
    final result = await callable.call<Map<String, dynamic>>(data);
    return result.data;
  }

  String _requiredString(Map<String, dynamic> response, String key) {
    final value = response[key];
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('The assistant returned an empty response.');
    }
    return value.trim();
  }
}
