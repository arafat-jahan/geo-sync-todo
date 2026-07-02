import 'package:geo_sync_todo/core/isar_collections/todo_collection.dart';
import 'package:geo_sync_todo/features/todo/data/models/todo_model.dart';
import 'package:geo_sync_todo/features/todo/domain/entities/todo_entity.dart';
import 'package:isar/isar.dart';

abstract class TodoLocalDataSource {
  Future<List<TodoModel>> getTodos();

  Future<void> saveTodos(List<TodoModel> todos);

  Future<void> saveTodo(TodoModel todo);

  Future<TodoModel?> getTodoById(String id);

  Future<List<TodoModel>> getPendingTodos();

  Future<void> deleteTodo(String id);
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final Isar isar;

  TodoLocalDataSourceImpl(this.isar);

  @override
  Future<List<TodoModel>> getTodos() async {
    final collections = await isar.todoCollections.where().findAll();
    return collections
        .map((c) => TodoModel.fromEntity(c.toEntity()))
        .toList();
  }

  @override
  Future<void> saveTodos(List<TodoModel> todos) async {
    final collections =
        todos.map((t) => TodoCollection.fromEntity(t.toEntity())).toList();
    await isar.writeTxn(() async {
      await isar.todoCollections.putAll(collections);
    });
  }

  @override
  Future<void> saveTodo(TodoModel todo) async {
    final collection = TodoCollection.fromEntity(todo.toEntity());
    await isar.writeTxn(() async {
      await isar.todoCollections.put(collection);
    });
  }

  @override
  Future<TodoModel?> getTodoById(String id) async {
    final collection =
        await isar.todoCollections.filter().todoIdEqualTo(id).findFirst();
    if (collection == null) return null;
    return TodoModel.fromEntity(collection.toEntity());
  }

  @override
  Future<List<TodoModel>> getPendingTodos() async {
    final collections = await isar.todoCollections
        .filter()
        .syncStatusEqualTo(SyncStatus.pendingUpdate)
        .or()
        .syncStatusEqualTo(SyncStatus.pendingCreate)
        .or()
        .syncStatusEqualTo(SyncStatus.pendingDelete)
        .findAll();
    return collections
        .map((c) => TodoModel.fromEntity(c.toEntity()))
        .toList();
  }

  @override
  Future<void> deleteTodo(String id) async {
    await isar.writeTxn(() async {
      final idToDelete =
          await isar.todoCollections.filter().todoIdEqualTo(id).idProperty().findFirst();
      if (idToDelete != null) {
        await isar.todoCollections.delete(idToDelete);
      }
    });
  }
}
