import 'package:flutter_test/flutter_test.dart';
import 'package:student_behavior_app/models/student.dart';
import 'package:student_behavior_app/models/behavior_event.dart';

void main() {
  group('Student Model Tests', () {
    test('Student default constructor has correct default values', () {
      final student = Student(
        id: '1',
        name: 'Juan Perez',
      );

      expect(student.id, '1');
      expect(student.name, 'Juan Perez');
      expect(student.avatarUrl, '');
      expect(student.missingAssignments, 0);
      expect(student.behaviorStatus, 'Buena');
      expect(student.gender, 'Desconocido');
      expect(student.healthCondition, 'Ninguna');
      expect(student.totalPoints, 0);
      expect(student.isUsaer, false);
      expect(student.dimensionScores, isEmpty);
      expect(student.recentEvents, isEmpty);
    });

    test('Student fromJson and toJson work correctly', () {
      final json = {
        'id': '2',
        'name': 'Maria Lopez',
        'avatarUrl': 'http://example.com/avatar.png',
        'missingAssignments': 2,
        'behaviorStatus': 'Regular',
        'gender': 'Femenino',
        'healthCondition': 'Asma',
        'totalPoints': 10,
        'isUsaer': true,
        'dimensionScores': {'Participación': 5, 'Conducta': 5},
        'recentEvents': [],
      };

      final student = Student.fromJson(json);

      expect(student.id, '2');
      expect(student.name, 'Maria Lopez');
      expect(student.totalPoints, 10);
      expect(student.isUsaer, true);
      expect(student.dimensionScores['Participación'], 5);

      final toJsonResult = student.toJson();
      expect(toJsonResult['id'], '2');
      expect(toJsonResult['name'], 'Maria Lopez');
      expect(toJsonResult['totalPoints'], 10);
    });

    test('Student copyWith works correctly', () {
      final student = Student(
        id: '1',
        name: 'Juan Perez',
        totalPoints: 5,
      );

      final updatedStudent = student.copyWith(totalPoints: 10, isUsaer: true);

      expect(updatedStudent.id, '1');
      expect(updatedStudent.name, 'Juan Perez');
      expect(updatedStudent.totalPoints, 10);
      expect(updatedStudent.isUsaer, true);
      // Ensure the original student wasn't mutated
      expect(student.totalPoints, 5);
      expect(student.isUsaer, false);
    });
  });
}
