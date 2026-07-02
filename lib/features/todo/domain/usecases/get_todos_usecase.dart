import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/todo/domain/entities/todo_entity.dart';
import 'package:geo_sync_todo/features/todo/domain/repositories/todo_repository.dart';

class GetTodosUsecase implements UseCase<List<TodoEntity>, NoParams> {
  final TodoRepository repository;

  GetTodosUsecase(this.repository);

  @override
  Future<Either<Failure, List<TodoEntity>>> call(NoParams params) async {
    return await repository.getTodos();
  }
}
