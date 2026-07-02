import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/todo/domain/entities/todo_entity.dart';
import 'package:geo_sync_todo/features/todo/domain/repositories/todo_repository.dart';

class UpdateTodoUsecase implements UseCase<TodoEntity, UpdateTodoParams> {
  final TodoRepository repository;

  UpdateTodoUsecase(this.repository);

  @override
  Future<Either<Failure, TodoEntity>> call(UpdateTodoParams params) async {
    return await repository.updateTodo(
      todoId: params.todoId,
      isCompleted: params.isCompleted,
      updatedAt: params.updatedAt,
    );
  }
}

class UpdateTodoParams {
  final String todoId;
  final bool isCompleted;
  final DateTime updatedAt;

  UpdateTodoParams({
    required this.todoId,
    required this.isCompleted,
    required this.updatedAt,
  });
}
