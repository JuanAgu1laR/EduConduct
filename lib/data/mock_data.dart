import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/subject.dart';

/// Datos simulados (mock) de estudiantes para la primera clase de prueba.
List<Student> mockStudents1 = [
  const Student(id: '1', name: 'Ana García', behaviorStatus: 'Excelente', gender: 'Femenino'),
  const Student(id: '2', name: 'Carlos López', missingAssignments: 2, behaviorStatus: 'Necesita mejorar', gender: 'Masculino'),
  const Student(id: '3', name: 'María Rodríguez', gender: 'Femenino'),
  const Student(id: '4', name: 'José Martínez', behaviorStatus: 'Excelente', gender: 'Masculino'),
];

/// Datos simulados (mock) de estudiantes para la segunda clase de prueba.
List<Student> mockStudents2 = [
  const Student(id: '5', name: 'Laura Gómez', missingAssignments: 1, gender: 'Femenino'),
  const Student(id: '6', name: 'Pedro Sánchez', behaviorStatus: 'Excelente', gender: 'Masculino'),
];

/// Lista principal de materias simuladas que se muestra al inicializar la app
/// por primera vez o si la base de datos local está vacía.
List<Subject> mockSubjects = [
  Subject(
    id: 's1',
    name: 'Matemáticas',
    section: 'Primero A',
    room: 'Aula 101',
    themeColor: Colors.blue.shade700,
    students: List.from(mockStudents1),
  ),
  Subject(
    id: 's2',
    name: 'Historia',
    section: 'Tercero B',
    room: 'Aula 204',
    themeColor: Colors.orange.shade800,
    students: List.from(mockStudents2),
  ),
  Subject(
    id: 's3',
    name: 'Ciencias Naturales',
    section: 'Segundo A',
    room: 'Laboratorio 1',
    themeColor: Colors.green.shade800,
    students: List.from(mockStudents1),
  ),
  Subject(
    id: 's4',
    name: 'Literatura',
    section: 'Primero C',
    room: 'Aula 302',
    themeColor: Colors.deepPurple.shade700,
    students: List.from(mockStudents2),
  ),
];
