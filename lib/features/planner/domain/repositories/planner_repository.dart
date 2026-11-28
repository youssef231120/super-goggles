import 'package:file_picker/file_picker.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';

abstract interface class PlannerRepository {
  String newId(String userId, PlannerKind kind);

  Stream<List<PlannerItem>> watchItems(String userId);

  Future<void> save(PlannerItem item);

  Future<void> delete(PlannerItem item);

  Future<void> deleteAttachment({
    required String userId,
    required PlannerAttachment attachment,
  });

  Future<PlannerAttachment> uploadAttachment({
    required String userId,
    required PlannerKind kind,
    required String itemId,
    required PlatformFile file,
    void Function(double progress)? onProgress,
  });
}
