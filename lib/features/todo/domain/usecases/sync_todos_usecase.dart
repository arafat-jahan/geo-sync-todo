import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/todo/domain/repositories/todo_repository.dart';

class SyncTodosUsecase implements UseCase<void, NoParams> {
  final TodoRepository repository;

  SyncTodosUsecase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.syncTodos();
  }
}
