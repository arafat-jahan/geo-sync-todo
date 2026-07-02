import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/features/todo/domain/entities/todo_entity.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<TodoEntity>>> getTodos();

  Future<Either<Failure, TodoEntity>> updateTodo({
    required String todoId,
    required bool isCompleted,
    required DateTime updatedAt,
  });

  Future<Either<Failure, void>> syncTodos();

  Future<Either<Failure, List<TodoEntity>>> getPendingTodos();
}
