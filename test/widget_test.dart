// Tests for StudentModel's Firestore conversion. They don't need Firebase, so
// they run with a plain `flutter test`.

import 'package:flutter_test/flutter_test.dart';

import 'package:aut_cse464_class_project/models/student_model.dart';

void main() {
  test('fromJson reads an int cgpa as a double and keeps the docId', () {
    final student = StudentModel.fromJson(
      {'id': 2210001, 'name': 'Jannat', 'department': 'CSE', 'cgpa': 4},
      docId: 'abc123',
    );

    expect(student.docId, 'abc123');
    expect(student.id, 2210001);
    expect(student.cgpa, 4.0);
    expect(student.cgpa, isA<double>());
  });

  test('toJson round-trips and does not store docId', () {
    final student = StudentModel(
      docId: 'abc123',
      id: 2210001,
      name: 'Jannat',
      department: 'CSE',
      cgpa: 3.75,
    );

    final json = student.toJson();
    expect(json.containsKey('docId'), isFalse);

    final back = StudentModel.fromJson(json, docId: 'abc123');
    expect(back.toJson(), json);
  });

  test('copyWith changes only the given fields', () {
    final student = StudentModel(
      docId: 'abc123',
      id: 2210001,
      name: 'Jannat',
      department: 'CSE',
      cgpa: 3.75,
    );

    final updated = student.copyWith(cgpa: 3.9);
    expect(updated.cgpa, 3.9);
    expect(updated.name, 'Jannat');
    expect(updated.docId, 'abc123');
  });
}
