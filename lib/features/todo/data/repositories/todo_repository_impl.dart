import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/features/todo/data/datasources/todo_local_data_source.dart';
import 'package:geo_sync_todo/features/todo/data/datasources/todo_remote_data_source.dart';
import 'package:geo_sync_todo/features/todo/data/models/todo_model.dart';
import 'package:geo_sync_todo/features/todo/domain/entities/todo_entity.dart';
import 'package:geo_sync_todo/features/todo/domain/repositories/todo_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;
  final TodoLocalDataSource localDataSource;
  final Connectivity connectivity;

  TodoRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.connectivity,
  });

  @override
  Future<Either<Failure, List<TodoEntity>>> getTodos() async {
    try {
      final connectivityResults = await connectivity.checkConnectivity();
      final isOnline = !connectivityResults.contains(ConnectivityResult.none);
      if (isOnline) {
        final remoteTodos = await remoteDataSource.getTodos();
        await localDataSource.saveTodos(remoteTodos);
        return Right(remoteTodos.map((e) => e.toEntity()).toList());
      } else {
        final localTodos = await localDataSource.getTodos();
        return Right(localTodos.map((e) => e.toEntity()).toList());
      }
    } catch (e) {
      try {
        final localTodos = await localDataSource.getTodos();
        return Right(localTodos.map((e) => e.toEntity()).toList());
      } catch (e) {
        return Left(CacheFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, TodoEntity>> updateTodo({
    required String todoId,
    required bool isCompleted,
    required DateTime updatedAt,
  }) async {
    try {
      final connectivityResults = await connectivity.checkConnectivity();
      final isOnline = !connectivityResults.contains(ConnectivityResult.none);
      TodoModel todo;

      if (isOnline) {
        todo = await remoteDataSource.updateTodo(
          todoId: todoId,
          isCompleted: isCompleted,
          updatedAt: updatedAt,
        );
        await localDataSource.saveTodo(todo);
      } else {
        final existingTodo = await localDataSource.getTodoById(todoId);
        if (existingTodo != null) {
          todo = existingTodo.copyWith(
            isCompleted: isCompleted,
            updatedAt: updatedAt,
            syncStatus: SyncStatus.pendingUpdate,
          );
          await localDataSource.saveTodo(todo);
        } else {
          return const Left(CacheFailure('Todo not found'));
        }
      }

      return Right(todo.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> syncTodos() async {
    try {
      final pendingTodos = await localDataSource.getPendingTodos();
      if (pendingTodos.isEmpty) {
        return const Right(null);
      }

      final changes = pendingTodos.map((todo) {
        return {
          'todo_id': todo.id,
          'is_completed': todo.isCompleted,
          'updated_at': todo.updatedAt.toIso8601String(),
        };
      }).toList();

      await remoteDataSource.syncTodos(changes: changes);

      await localDataSource.saveTodos(
        pendingTodos
            .map((todo) => todo.copyWith(syncStatus: SyncStatus.synced))
            .toList(),
      );

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TodoEntity>>> getPendingTodos() async {
    try {
      final pendingTodos = await localDataSource.getPendingTodos();
      return Right(pendingTodos.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
