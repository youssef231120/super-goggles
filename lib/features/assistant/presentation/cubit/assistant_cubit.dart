import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';
import 'package:smart_student_planner/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:smart_student_planner/features/assistant/presentation/cubit/assistant_state.dart';

class AssistantCubit extends Cubit<AssistantState> {
  AssistantCubit({required this.userId, required this.repository})
    : super(const AssistantState());

  final String userId;
  final AssistantRepository repository;
  StreamSubscription<List<StudyConversation>>? _conversationsSubscription;
  StreamSubscription<List<StudyMessage>>? _messagesSubscription;

  void watchConversations() {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    _conversationsSubscription?.cancel();
    _conversationsSubscription = repository.watchConversations(userId).listen(
      (conversations) => emit(
        state.copyWith(conversations: conversations, isLoading: false),
      ),
      onError: (Object error, StackTrace stackTrace) {
        emit(
          state.copyWith(
            isLoading: false,
            failure: _failureFor(error),
          ),
        );
      },
    );
  }

  Future<void> startConversation({
    required String subjectId,
    required String subjectName,
  }) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    try {
      final conversation = await repository.createConversation(
        userId: userId,
        subjectId: subjectId,
        subjectName: subjectName,
      );
      await openConversation(conversation);
    } catch (error) {
      emit(
        state.copyWith(isLoading: false, failure: _failureFor(error)),
      );
    }
  }

  Future<void> openConversation(StudyConversation conversation) async {
    await _messagesSubscription?.cancel();
    emit(
      state.copyWith(
        activeConversation: conversation,
        messages: const [],
        isLoading: true,
        clearFailure: true,
      ),
    );
    _messagesSubscription = repository
        .watchMessages(userId: userId, conversationId: conversation.id)
        .listen(
          (messages) => emit(state.copyWith(messages: messages, isLoading: false)),
          onError: (Object error, StackTrace stackTrace) {
            emit(
              state.copyWith(
                isLoading: false,
                failure: _failureFor(error),
              ),
            );
          },
        );
  }

  Future<void> sendMessage(
    String content,
    String languageCode, {
    String? materialId,
  }) async {
    final conversation = state.activeConversation;
    if (conversation == null || state.isSending || content.trim().isEmpty) {
      return;
    }
    emit(state.copyWith(isSending: true, clearFailure: true));
    try {
      await repository.sendMessage(
        userId: userId,
        conversation: conversation,
        content: content.trim(),
        languageCode: languageCode,
        history: state.messages,
        materialId: materialId,
      );
      emit(state.copyWith(isSending: false));
    } catch (error) {
      emit(
        state.copyWith(
          isSending: false,
          failure: _failureFor(error),
        ),
      );
    }
  }

  Future<void> summarizeMaterial({
    required String materialId,
    required String languageCode,
  }) async {
    final conversation = state.activeConversation;
    if (conversation == null || state.isSending) return;
    emit(state.copyWith(isSending: true, clearFailure: true));
    try {
      await repository.summarizeMaterial(
        userId: userId,
        conversation: conversation,
        materialId: materialId,
        languageCode: languageCode,
      );
      emit(state.copyWith(isSending: false));
    } catch (error) {
      emit(
        state.copyWith(
          isSending: false,
          failure: _failureFor(error),
        ),
      );
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    try {
      await repository.deleteConversation(
        userId: userId,
        conversationId: conversationId,
      );
      if (state.activeConversation?.id == conversationId) {
        await _messagesSubscription?.cancel();
        emit(state.copyWith(clearActiveConversation: true, messages: const []));
      }
    } catch (error) {
      emit(state.copyWith(failure: _failureFor(error)));
    }
  }

  void showHistory() {
    _messagesSubscription?.cancel();
    emit(state.copyWith(clearActiveConversation: true, messages: const []));
  }

  AssistantFailure _failureFor(Object error) {
    if (error is FirebaseFunctionsException) {
      return switch (error.code) {
        'resource-exhausted' => AssistantFailure.rateLimited,
        'failed-precondition' => AssistantFailure.unsupportedMaterial,
        'internal' || 'invalid-argument' => AssistantFailure.invalidResponse,
        'permission-denied' || 'unauthenticated' =>
          AssistantFailure.permissionDenied,
        'unavailable' || 'deadline-exceeded' => AssistantFailure.unavailable,
        _ => AssistantFailure.unknown,
      };
    }
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' || 'unauthenticated' =>
          AssistantFailure.permissionDenied,
        'unavailable' || 'network-request-failed' =>
          AssistantFailure.unavailable,
        _ => AssistantFailure.unknown,
      };
    }
    return error is FormatException
        ? AssistantFailure.invalidResponse
        : AssistantFailure.unknown;
  }

  @override
  Future<void> close() async {
    await _conversationsSubscription?.cancel();
    await _messagesSubscription?.cancel();
    await super.close();
  }
}
