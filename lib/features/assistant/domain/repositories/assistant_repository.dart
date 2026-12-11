import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';

abstract interface class AssistantRepository {
  Stream<List<StudyConversation>> watchConversations(String userId);

  Stream<List<StudyMessage>> watchMessages({
    required String userId,
    required String conversationId,
  });

  Future<StudyConversation> createConversation({
    required String userId,
    required String subjectId,
    required String subjectName,
  });

  Future<void> deleteConversation({
    required String userId,
    required String conversationId,
  });

  Future<StudyMessage> sendMessage({
    required String userId,
    required StudyConversation conversation,
    required String content,
    required String languageCode,
    required List<StudyMessage> history,
    String? materialId,
  });

  Future<StudyMessage> summarizeMaterial({
    required String userId,
    required StudyConversation conversation,
    required String materialId,
    required String languageCode,
  });
}
