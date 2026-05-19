import 'package:student_behavior_app/models/behavior_event.dart';

/// Representa el perfil completo de un estudiante en el sistema EduConduct.
class Student {
  /// Identificador único del estudiante.
  final String id;
  
  /// Nombre completo del estudiante.
  final String name;
  
  /// URL o ruta local a la imagen de perfil del estudiante.
  final String avatarUrl;
  
  /// Contador de tareas o trabajos no entregados.
  final int missingAssignments;
  
  /// Estado general del comportamiento (ej. 'Buena', 'Regular', 'Requiere Atención').
  final String behaviorStatus; 
  
  /// Género del estudiante (ej. 'Masculino', 'Femenino', 'Desconocido').
  final String gender;
  
  /// Condición de salud o información médica relevante.
  final String healthCondition;
  
  // Características estilo ClassDojo
  /// Puntuación total acumulada por el estudiante.
  final int totalPoints;
  
  /// Indica si el estudiante pertenece o requiere apoyo de USAER (Educación Especial).
  final bool isUsaer;
  
  /// Mapa que almacena los puntos acumulados por cada dimensión o habilidad específica.
  final Map<String, int> dimensionScores;
  
  /// Lista de los eventos conductuales más recientes registrados para el estudiante.
  final List<BehaviorEvent> recentEvents;

  /// Constructor principal con valores por defecto seguros.
  const Student({
    required this.id,
    required this.name,
    this.avatarUrl = '',
    this.missingAssignments = 0,
    this.behaviorStatus = 'Buena',
    this.gender = 'Desconocido',
    this.healthCondition = 'Ninguna',
    this.totalPoints = 0,
    this.isUsaer = false,
    this.dimensionScores = const {},
    this.recentEvents = const [],
  });

  /// Construye un [Student] a partir de un mapa JSON.
  /// Incluye mapeo seguro de tipos y valores por defecto si los campos no existen.
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String? ?? '',
      missingAssignments: json['missingAssignments'] as int? ?? 0,
      behaviorStatus: json['behaviorStatus'] as String? ?? 'Buena',
      gender: json['gender'] as String? ?? 'Desconocido',
      healthCondition: json['healthCondition'] as String? ?? 'Ninguna',
      totalPoints: json['totalPoints'] as int? ?? 0,
      isUsaer: json['isUsaer'] as bool? ?? false,
      dimensionScores: Map<String, int>.from(json['dimensionScores'] ?? {}),
      recentEvents: (json['recentEvents'] as List<dynamic>?)
              ?.map((e) => BehaviorEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convierte la instancia del estudiante a un formato JSON.
  /// Se encarga de serializar también la lista de eventos recientes.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarUrl': avatarUrl,
      'missingAssignments': missingAssignments,
      'behaviorStatus': behaviorStatus,
      'gender': gender,
      'healthCondition': healthCondition,
      'totalPoints': totalPoints,
      'isUsaer': isUsaer,
      'dimensionScores': dimensionScores,
      'recentEvents': recentEvents.map((e) => e.toJson()).toList(),
    };
  }

  /// Método para clonar un estudiante modificando atributos específicos.
  /// Es vital para mantener la inmutabilidad de los datos en Riverpod.
  Student copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    int? missingAssignments,
    String? behaviorStatus,
    String? gender,
    String? healthCondition,
    int? totalPoints,
    bool? isUsaer,
    Map<String, int>? dimensionScores,
    List<BehaviorEvent>? recentEvents,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      missingAssignments: missingAssignments ?? this.missingAssignments,
      behaviorStatus: behaviorStatus ?? this.behaviorStatus,
      gender: gender ?? this.gender,
      healthCondition: healthCondition ?? this.healthCondition,
      totalPoints: totalPoints ?? this.totalPoints,
      isUsaer: isUsaer ?? this.isUsaer,
      dimensionScores: dimensionScores ?? this.dimensionScores,
      recentEvents: recentEvents ?? this.recentEvents,
    );
  }
}
