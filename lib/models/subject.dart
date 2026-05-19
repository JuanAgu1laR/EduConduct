import 'package:flutter/material.dart';
import 'student.dart';

/// Representa una clase, materia o grupo escolar dentro del sistema EduConduct.
class Subject {
  /// Identificador único de la materia o grupo.
  final String id;
  
  /// Nombre de la materia (ej. 'Matemáticas', 'Historia').
  final String name;
  
  /// Sección o grupo al que pertenece (ej. '1A', '3B').
  final String section;
  
  /// Aula o salón donde se imparte (ej. 'Aula 4', 'Laboratorio').
  final String room;
  
  /// Color representativo para la interfaz de usuario (tarjetas y detalles).
  final Color themeColor;
  
  /// Lista de estudiantes enrolados en esta materia o grupo.
  final List<Student> students;

  /// Constructor principal para instanciar un grupo o materia.
  const Subject({
    required this.id,
    required this.name,
    required this.section,
    required this.room,
    required this.themeColor,
    required this.students,
  });

  /// Deserializa un objeto [Subject] desde un mapa JSON.
  /// Convierte el entero guardado como color nuevamente a [Color]
  /// e hidrata la lista de objetos [Student] internos.
  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      section: json['section'] as String,
      room: json['room'] as String,
      themeColor: Color(json['themeColor'] as int),
      students: (json['students'] as List<dynamic>?)
              ?.map((e) => Student.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Serializa la materia y su lista de estudiantes a un mapa JSON.
  /// Ideal para almacenamiento persistente en SharedPreferences.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'section': section,
      'room': room,
      'themeColor': themeColor.value,
      'students': students.map((e) => e.toJson()).toList(),
    };
  }

  /// Crea una copia inmutable de la materia, actualizando solo las propiedades proporcionadas.
  Subject copyWith({
    String? id,
    String? name,
    String? section,
    String? room,
    Color? themeColor,
    List<Student>? students,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      section: section ?? this.section,
      room: room ?? this.room,
      themeColor: themeColor ?? this.themeColor,
      students: students ?? this.students,
    );
  }
}
