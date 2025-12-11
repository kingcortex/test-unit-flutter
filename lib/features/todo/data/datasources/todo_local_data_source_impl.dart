import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/todo.dart';
import '../models/todo_model.dart';
import 'todo_local_data_source.dart';

const CACHED_TODOS = 'CACHED_TODOS';

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final SharedPreferences sharedPreferences;

  TodoLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<Todo>> getAllTodos() async {
    final jsonString = sharedPreferences.getString(CACHED_TODOS);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => TodoModel.fromJson(json)).toList();
    } else {
      return [];
    }
  }

  @override
  Future<Todo> getTodoById(String id) async {
    final todos = await getAllTodos();
    return todos.firstWhere(
      (todo) => todo.id == id,
      orElse: () => throw Exception('Todo not found'),
    );
  }

  @override
  Future<void> addTodo(Todo todo) async {
    final todos = await getAllTodos();
    final todoModels = todos.map((t) => TodoModel.fromEntity(t)).toList();
    todoModels.add(TodoModel.fromEntity(todo));
    await _cacheTodos(todoModels);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final todos = await getAllTodos();
    final todoModels = todos.map((t) => TodoModel.fromEntity(t)).toList();
    final index = todoModels.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      todoModels[index] = TodoModel.fromEntity(todo);
      await _cacheTodos(todoModels);
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    final todos = await getAllTodos();
    final todoModels = todos.map((t) => TodoModel.fromEntity(t)).toList();
    todoModels.removeWhere((t) => t.id == id);
    await _cacheTodos(todoModels);
  }

  Future<void> _cacheTodos(List<TodoModel> todos) async {
    final jsonList = todos.map((todo) => todo.toJson()).toList();
    await sharedPreferences.setString(CACHED_TODOS, json.encode(jsonList));
  }
}
