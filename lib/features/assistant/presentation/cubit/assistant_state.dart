import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';

enum AssistantFailure {
  unavailable,
  permissionDenied,
  rateLimited,
  unsupportedMaterial,
  invalidResponse,
  unknown,
}

class AssistantState extends Equatable {
  const AssistantState({
    this.conversations = const [],
    this.messages = const [],
    this.activeConversation,
    this.isLoading = false,
    this.isSending = false,
    this.failure,
  });

  final List<StudyConversation> conversations;
  final List<StudyMessage> messages;
  final StudyConversation? activeConversation;
  final bool isLoading;
  final bool isSending;
  final AssistantFailure? failure;

  AssistantState copyWith({
    List<StudyConversation>? conversations,
    List<StudyMessage>? messages,
    StudyConversation? activeConversation,
    bool clearActiveConversation = false,
    bool? isLoading,
    bool? isSending,
    AssistantFailure? failure,
    bool clearFailure = false,
  }) => AssistantState(
    conversations: conversations ?? this.conversations,
    messages: messages ?? this.messages,
    activeConversation: clearActiveConversation
        ? null
        : activeConversation ?? this.activeConversation,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    conversations,
    messages,
    activeConversation,
    isLoading,
    isSending,
    failure,
  ];
}
