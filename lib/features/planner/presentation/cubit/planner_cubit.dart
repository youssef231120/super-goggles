import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';

enum PlannerLoadStatus { initial, loading, success, failure }

class PlannerState {
  const PlannerState({
    this.status = PlannerLoadStatus.initial,
    this.items = const [],
    this.errorCode,
    this.uploadProgress,
  });

  final PlannerLoadStatus status;
  final List<PlannerItem> items;
  final String? errorCode;
  final double? uploadProgress;

  PlannerState copyWith({
    PlannerLoadStatus? status,
    List<PlannerItem>? items,
    String? errorCode,
    bool clearError = false,
    double? uploadProgress,
    bool clearUploadProgress = false,
  }) => PlannerState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    uploadProgress: clearUploadProgress
        ? null
        : uploadProgress ?? this.uploadProgress,
  );
}

class PlannerCubit extends Cubit<PlannerState> {
  PlannerCubit({required this.userId, required this.repository})
    : super(const PlannerState());

  final String userId;
  final PlannerRepository repository;
  StreamSubscription<List<PlannerItem>>? _subscription;

  List<PlannerItem> get items => state.items;

  void watch() {
    _subscription?.cancel();
    emit(state.copyWith(status: PlannerLoadStatus.loading, clearError: true));
    _subscription = repository
        .watchItems(userId)
        .listen(
          (items) => emit(
            state.copyWith(
              status: PlannerLoadStatus.success,
              items: items,
              clearError: true,
            ),
          ),
          onError: (Object error, StackTrace stackTrace) {
            emit(
              state.copyWith(
                status: PlannerLoadStatus.failure,
                errorCode: _failureCode(error),
              ),
            );
          },
        );
  }

  Future<void> refresh() async {
    final loading = stream.firstWhere(
      (state) => state.status == PlannerLoadStatus.loading,
    );
    watch();
    await loading;
    await stream.firstWhere(
      (state) =>
          state.status == PlannerLoadStatus.success ||
          state.status == PlannerLoadStatus.failure,
    );
  }

  Future<void> save(PlannerItem item) async {
    try {
      final savedItem = item.copyWith(userId: userId);
      await repository.save(savedItem);
      final items = state.items.toList();
      final existingIndex = items.indexWhere(
        (existing) =>
            existing.id == savedItem.id && existing.kind == savedItem.kind,
      );
      if (existingIndex == -1) {
        items.add(savedItem);
      } else {
        items[existingIndex] = savedItem;
      }
      emit(state.copyWith(items: items, clearError: true));
    } on Object catch (error, stackTrace) {
      _logFailure('save', error, stackTrace);
      emit(
        state.copyWith(
          status: PlannerLoadStatus.failure,
          errorCode: _failureCode(error),
        ),
      );
      rethrow;
    }
  }

  Future<void> delete(PlannerItem item) async {
    try {
      await repository.delete(item);
      emit(
        state.copyWith(
          items: state.items
              .where(
                (existing) =>
                    existing.id != item.id || existing.kind != item.kind,
              )
              .toList(growable: false),
          clearError: true,
        ),
      );
    } on Object catch (error, stackTrace) {
      _logFailure('delete', error, stackTrace);
      emit(
        state.copyWith(
          status: PlannerLoadStatus.failure,
          errorCode: _failureCode(error),
        ),
      );
      rethrow;
    }
  }

  Future<void> deleteAttachment(PlannerAttachment attachment) async {
    try {
      await repository.deleteAttachment(userId: userId, attachment: attachment);
      emit(state.copyWith(clearError: true));
    } on Object catch (error, stackTrace) {
      _logFailure('delete attachment', error, stackTrace);
      emit(
        state.copyWith(
          status: PlannerLoadStatus.failure,
          errorCode: _failureCode(error),
        ),
      );
      rethrow;
    }
  }

  Future<PlannerAttachment> uploadAttachment({
    required PlannerKind kind,
    required String itemId,
    required PlatformFile file,
  }) async {
    try {
      final attachment = await repository.uploadAttachment(
        userId: userId,
        kind: kind,
        itemId: itemId,
        file: file,
        onProgress: (progress) =>
            emit(state.copyWith(uploadProgress: progress, clearError: true)),
      );
      emit(state.copyWith(clearUploadProgress: true));
      return attachment;
    } on Object catch (error, stackTrace) {
      _logFailure('upload attachment', error, stackTrace);
      emit(
        state.copyWith(
          status: PlannerLoadStatus.failure,
          errorCode: _failureCode(error),
          clearUploadProgress: true,
        ),
      );
      rethrow;
    }
  }

  String _failureCode(Object error) {
    if (error is FirebaseException) return error.code;
    if (error is ArgumentError) return 'invalid-input';
    return 'unknown';
  }

  void _logFailure(String operation, Object error, StackTrace stackTrace) {
    debugPrint('Planner $operation failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
