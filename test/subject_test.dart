import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_behavior_app/models/subject.dart';
import 'package:student_behavior_app/models/student.dart';

void main() {
  group('Subject Model Tests', () {
    test('Subject default constructor creates valid object', () {
      const subject = Subject(
        id: '101',
        name: 'Matemáticas',
        section: '1A',
        room: 'Aula 3',
        themeColor: Colors.blue,
        students: [],
      );

      expect(subject.id, '101');
      expect(subject.name, 'Matemáticas');
      expect(subject.section, '1A');
      expect(subject.students.length, 0);
    });

    test('Subject fromJson and toJson work correctly', () {
      final json = {
        'id': '102',
        'name': 'Historia',
        'section': '2B',
        'room': 'Aula 5',
        'themeColor': Colors.red.value,
        'students': [
          {
            'id': 's1',
            'name': 'Pedro',
            'avatarUrl': '',
            'missingAssignments': 0,
            'behaviorStatus': 'Buena',
            'gender': 'Masculino',
            'healthCondition': 'Ninguna',
            'totalPoints': 0,
            'isUsaer': false,
            'dimensionScores': {},
            'recentEvents': [],
          }
        ],
      };

      final subject = Subject.fromJson(json);

      expect(subject.id, '102');
      expect(subject.name, 'Historia');
      expect(subject.themeColor.value, Colors.red.value);
      expect(subject.students.length, 1);
      expect(subject.students.first.name, 'Pedro');

      final toJsonResult = subject.toJson();
      expect(toJsonResult['id'], '102');
      expect(toJsonResult['name'], 'Historia');
      expect((toJsonResult['students'] as List).length, 1);
      expect((toJsonResult['students'] as List).first['name'], 'Pedro');
    });
  });
}
