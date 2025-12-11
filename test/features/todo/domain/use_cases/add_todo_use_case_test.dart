import 'package:dartz/dartz.dart';
import 'package:example_1/core/errors/failures.dart';
import 'package:example_1/features/todo/domain/entities/todo.dart';
import 'package:example_1/features/todo/domain/repositories/todo_repository.dart';
import 'package:example_1/features/todo/domain/usecases/add_todo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'add_todo_use_case_test.mocks.dart';

@GenerateMocks([TodoRepository])
void main() {
  late AddTodo usecase;
  late MockTodoRepository mockTodoRepository;

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    usecase = AddTodo(mockTodoRepository);
  });

  group('AddTodo', () {
    final tTodo = Todo(
      id: '1',
      title: 'Test Todo',
      description: 'Test Description',
      isCompleted: false,
      createdAt: DateTime(2023, 12, 10),
    );

    final tAddTodoParams = AddTodoParams(todo: tTodo);

    test(
      'should add todo successfully when repository call is successful',
      () async {
        // arrange
        when(
          mockTodoRepository.addTodo(any),
        ).thenAnswer((_) async => const Right(null));

        // act
        final result = await usecase(tAddTodoParams);

        // assert
        expect(result, const Right(null));
        verify(mockTodoRepository.addTodo(tTodo));
        verifyNoMoreInteractions(mockTodoRepository);
      },
    );

    test('should return CacheFailure when repository call fails', () async {
      // arrange
      when(
        mockTodoRepository.addTodo(any),
      ).thenAnswer((_) async => Left(CacheFailure()));

      // act
      final result = await usecase(tAddTodoParams);

      // assert
      expect(result, Left(CacheFailure()));
      verify(mockTodoRepository.addTodo(tTodo));
      verifyNoMoreInteractions(mockTodoRepository);
    });

    test(
      'should return ServerFailure when repository returns server error',
      () async {
        // arrange
        when(
          mockTodoRepository.addTodo(any),
        ).thenAnswer((_) async => Left(ServerFailure()));

        // act
        final result = await usecase(tAddTodoParams);

        // assert
        expect(result, Left(ServerFailure()));
        verify(mockTodoRepository.addTodo(tTodo));
        verifyNoMoreInteractions(mockTodoRepository);
      },
    );

    test('should pass correct todo to repository', () async {
      // arrange
      when(
        mockTodoRepository.addTodo(any),
      ).thenAnswer((_) async => const Right(null));

      // act
      await usecase(tAddTodoParams);

      // assert
      verify(mockTodoRepository.addTodo(tTodo));
    });

    test('should call repository with exact todo parameters', () async {
      // arrange
      final specificTodo = Todo(
        id: '123',
        title: 'Specific Todo',
        description: 'Specific Description',
        isCompleted: true,
        createdAt: DateTime(2023, 12, 15),
      );
      final params = AddTodoParams(todo: specificTodo);

      when(
        mockTodoRepository.addTodo(any),
      ).thenAnswer((_) async => const Right(null));

      // act
      await usecase(params);

      // assert
      final captured = verify(mockTodoRepository.addTodo(captureAny)).captured;
      expect(captured.length, 1);
      final capturedTodo = captured[0] as Todo;
      expect(capturedTodo.id, specificTodo.id);
      expect(capturedTodo.title, specificTodo.title);
      expect(capturedTodo.description, specificTodo.description);
      expect(capturedTodo.isCompleted, specificTodo.isCompleted);
      expect(capturedTodo.createdAt, specificTodo.createdAt);
    });
  });
}
