import 'package:smart_student_planner/core/ai/ai_study_service.dart';
import 'package:smart_student_planner/features/assistant/data/datasources/firestore_assistant_data_source.dart';
import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';
import 'package:smart_student_planner/features/assistant/domain/repositories/assistant_repository.dart';

class FirestoreAssistantRepository implements AssistantRepository {
  FirestoreAssistantRepository({
    required this.dataSource,
    required this.aiStudyService,
  });

  final FirestoreAssistantDataSource dataSource;
  final AiStudyService aiStudyService;

  @override
  Stream<List<StudyConversation>> watchConversations(String userId) =>
      dataSource.watchConversations(userId);

  @override
  Stream<List<StudyMessage>> watchMessages({
    required String userId,
    required String conversationId,
  }) => dataSource.watchMessages(
    userId: userId,
    conversationId: conversationId,
  );

  @override
  Future<StudyConversation> createConversation({
    required String userId,
    required String subjectId,
    required String subjectName,
  }) => dataSource.createConversation(
    userId: userId,
    subjectId: subjectId,
    subjectName: subjectName,
  );

  @override
  Future<void> deleteConversation({
    required String userId,
    required String conversationId,
  }) => dataSource.deleteConversation(
    userId: userId,
    conversationId: conversationId,
  );

  @override
  Future<StudyMessage> sendMessage({
    required String userId,
    required StudyConversation conversation,
    required String content,
    required String languageCode,
    required List<StudyMessage> history,
    String? materialId,
  }) async {
    final normalizedContent = content.trim().replaceAll(RegExp(r'\s+'), ' ');
    final title = conversation.title == conversation.subjectName
        ? normalizedContent.substring(
            0,
            normalizedContent.length > 48 ? 48 : normalizedContent.length,
          )
        : null;
    await dataSource.saveMessage(
      userId: userId,
      conversationId: conversation.id,
      role: StudyMessageRole.user,
      content: normalizedContent,
      title: title,
    );
    final answer = await aiStudyService.ask(
      subjectId: conversation.subjectId,
      question: normalizedContent,
      languageCode: languageCode,
      materialId: materialId,
      history: _recentHistory(history),
    );
    return dataSource.saveMessage(
      userId: userId,
      conversationId: conversation.id,
      role: StudyMessageRole.assistant,
      content: answer,
    );
  }

  List<Map<String, String>> _recentHistory(List<StudyMessage> history) {
    final messages = history
        .where((message) => message.content.trim().isNotEmpty)
        .toList(growable: false);
    final recent = messages.length > 12
        ? messages.sublist(messages.length - 12)
        : messages;
    return recent
        .map(
          (message) => {
            'role': message.role.name,
            'content': message.content.length > 2000
                ? message.content.substring(0, 2000)
                : message.content,
          },
        )
        .toList(growable: false);
  }

  @override
  Future<StudyMessage> summarizeMaterial({
    required String userId,
    required StudyConversation conversation,
    required String materialId,
    required String languageCode,
  }) async {
    final summary = await aiStudyService.summarizeMaterial(
      subjectId: conversation.subjectId,
      materialId: materialId,
      languageCode: languageCode,
    );
    return dataSource.saveMessage(
      userId: userId,
      conversationId: conversation.id,
      role: StudyMessageRole.assistant,
      content: summary,
    );
  }
}
