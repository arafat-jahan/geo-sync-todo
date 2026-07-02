import 'package:geo_sync_todo/core/network/dio_client.dart';
import 'package:geo_sync_todo/features/todo/data/models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();

  Future<TodoModel> updateTodo({
    required String todoId,
    required bool isCompleted,
    required DateTime updatedAt,
  });

  Future<void> syncTodos({
    required List<Map<String, dynamic>> changes,
  });
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final DioClient dioClient;

  TodoRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<TodoModel>> getTodos() async {
    final response = await dioClient.dio.get('/api/v1/todos');
    final List<dynamic> data = response.data as List;
    return data.map((json) => TodoModel.fromJson(json)).toList();
  }

  @override
  Future<TodoModel> updateTodo({
    required String todoId,
    required bool isCompleted,
    required DateTime updatedAt,
  }) async {
    final response = await dioClient.dio.patch(
      '/api/v1/todos/$todoId',
      data: {
        'is_completed': isCompleted,
        'updated_at': updatedAt.toIso8601String(),
      },
    );
    return TodoModel.fromJson(response.data);
  }

  @override
  Future<void> syncTodos({
    required List<Map<String, dynamic>> changes,
  }) async {
    await dioClient.dio.post(
      '/api/v1/todos/sync',
      data: {'changes': changes},
    );
  }
}
