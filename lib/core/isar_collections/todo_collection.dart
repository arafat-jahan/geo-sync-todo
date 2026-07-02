import 'package:geo_sync_todo/features/todo/domain/entities/todo_entity.dart';
import 'package:isar/isar.dart';

part 'todo_collection.g.dart';

@collection
class TodoCollection {
  Id id = Isar.autoIncrement;
  @Index(unique: true, replace: true)
  late String todoId;
  late String title;
  late bool isCompleted;
  late DateTime createdAt;
  late DateTime updatedAt;
  @Enumerated(EnumType.name)
  late SyncStatus syncStatus;

  TodoEntity toEntity() {
    return TodoEntity(
      id: todoId,
      title: title,
      isCompleted: isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
      syncStatus: syncStatus,
    );
  }

  static TodoCollection fromEntity(TodoEntity entity) {
    return TodoCollection()
      ..todoId = entity.id
      ..title = entity.title
      ..isCompleted = entity.isCompleted
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt
      ..syncStatus = entity.syncStatus;
  }
}
