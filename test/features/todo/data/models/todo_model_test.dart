import 'package:example_1/features/todo/data/models/todo_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson should return a valid TodoModel', () {
    final json = {
      'id': '1',
      'title': 'Test',
      'description': 'Desc',
      'isCompleted': true,
      'createdAt': '2024-01-20T12:00:00.000Z',
    };

    final model = TodoModel.fromJson(json);

    expect(model.id, '1');
    expect(model.title, 'Test');
    expect(model.description, 'Desc');
    expect(model.isCompleted, true);
    expect(model.createdAt, DateTime.parse('2024-01-20T12:00:00.000Z'));
  });
}
