import 'package:file_picker/file_picker.dart';
import 'package:smart_student_planner/features/planner/data/datasources/planner_data_source.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';

class FirebasePlannerRepository implements PlannerRepository {
  const FirebasePlannerRepository(this._dataSource);

  final PlannerDataSource _dataSource;

  @override
  String newId(String userId, PlannerKind kind) =>
      _dataSource.newId(userId, kind);

  @override
  Stream<List<PlannerItem>> watchItems(String userId) =>
      _dataSource.watchItems(userId);

  @override
  Future<void> save(PlannerItem item) => _dataSource.save(item);

  @override
  Future<void> delete(PlannerItem item) => _dataSource.delete(item);

  @override
  Future<void> deleteAttachment({
    required String userId,
    required PlannerAttachment attachment,
  }) => _dataSource.deleteAttachment(
    userId: userId,
    attachment: attachment,
  );

  @override
  Future<PlannerAttachment> uploadAttachment({
    required String userId,
    required PlannerKind kind,
    required String itemId,
    required PlatformFile file,
    void Function(double progress)? onProgress,
  }) => _dataSource.uploadAttachment(
    userId: userId,
    kind: kind,
    itemId: itemId,
    file: file,
    onProgress: onProgress,
  );
}
