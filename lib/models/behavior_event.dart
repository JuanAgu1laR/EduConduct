/// Representa un evento o incidencia conductual registrada para un estudiante.
class BehaviorEvent {
  /// Identificador único del evento.
  final String id;
  
  /// Identificador del estudiante al que pertenece este evento.
  final String studentId;
  
  /// Tipo de comportamiento: 'positive' (positivo), 'needs_work' (a mejorar), 'neutral' (neutral).
  final String type;
  
  /// Dimensión o habilidad evaluada (ej., 'Trabajo en equipo', 'Participación', 'Autocontrol').
  final String dimension;
  
  /// Descripción específica de la acción (ej., 'Ayudó a un compañero').
  final String description;
  
  /// Valor numérico asignado a este evento (puede ser positivo o negativo).
  final int points;
  
  /// Fecha y hora exacta en la que ocurrió o se registró el evento.
  final DateTime timestamp;
  
  /// Notas opcionales adicionales ingresadas por el docente.
  final String? notes;

  /// Constructor principal para crear una instancia de [BehaviorEvent].
  const BehaviorEvent({
    required this.id,
    required this.studentId,
    required this.type,
    required this.dimension,
    required this.description,
    required this.points,
    required this.timestamp,
    this.notes,
  });

  /// Crea una instancia de [BehaviorEvent] a partir de un mapa JSON.
  /// Útil para la deserialización desde SharedPreferences o Firestore.
  factory BehaviorEvent.fromJson(Map<String, dynamic> json) {
    return BehaviorEvent(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      type: json['type'] as String,
      dimension: json['dimension'] as String,
      description: json['description'] as String,
      points: json['points'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      notes: json['notes'] as String?,
    );
  }

  /// Convierte la instancia actual a un mapa JSON.
  /// Útil para la serialización antes de guardar en almacenamiento local o remoto.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'type': type,
      'dimension': dimension,
      'description': description,
      'points': points,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  /// Crea una copia inmutable del evento actual modificando únicamente los parámetros indicados.
  BehaviorEvent copyWith({
    String? id,
    String? studentId,
    String? type,
    String? dimension,
    String? description,
    int? points,
    DateTime? timestamp,
    String? notes,
  }) {
    return BehaviorEvent(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      type: type ?? this.type,
      dimension: dimension ?? this.dimension,
      description: description ?? this.description,
      points: points ?? this.points,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }
}
