import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../models/behavior_event.dart';

/// Servicio encargado de gestionar el almacenamiento persistente local
/// de clases, estudiantes y eventos utilizando [SharedPreferences].
class DatabaseService {
  /// Clave base para almacenar la lista de materias/clases.
  static const String _subjectsKey = 'educonduct_subjects';
  
  /// Clave base para almacenar el perfil del usuario.
  static const String _userProfileKey = 'educonduct_user_profile';

  /// Genera una clave única combinando el correo del usuario y la clave base
  /// para asegurar que los datos estén aislados por usuario (Offline Multi-tenant).
  String _getScopedKey(String userEmail, String baseKey) => '${userEmail}_$baseKey';

  // --- Materias (Clases) ---
  
  /// Obtiene la lista completa de materias para el usuario especificado.
  Future<List<Subject>> getSubjects(String userEmail) async {
    final prefs = await SharedPreferences.getInstance();
    final String? subjectsJson = prefs.getString(_getScopedKey(userEmail, _subjectsKey));
    if (subjectsJson == null) return [];
    
    final List<dynamic> decoded = jsonDecode(subjectsJson);
    return decoded.map((item) => Subject.fromJson(item)).toList();
  }

  /// Sobrescribe la lista completa de materias en la base de datos local.
  Future<void> saveSubjects(String userEmail, List<Subject> subjects) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(subjects.map((s) => s.toJson()).toList());
    await prefs.setString(_getScopedKey(userEmail, _subjectsKey), encoded);
  }

  /// Agrega una nueva materia a la lista existente, generándole un ID único basado en tiempo.
  Future<void> addSubject(String userEmail, Subject subject) async {
    final subjects = await getSubjects(userEmail);
    final newSubject = subject.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
    subjects.add(newSubject);
    await saveSubjects(userEmail, subjects);
  }

  /// Actualiza la información de una materia existente buscando su ID.
  Future<void> updateSubject(String userEmail, Subject updatedSubject) async {
    final subjects = await getSubjects(userEmail);
    final index = subjects.indexWhere((s) => s.id == updatedSubject.id);
    if (index != -1) {
      subjects[index] = updatedSubject;
      await saveSubjects(userEmail, subjects);
    }
  }

  /// Elimina una materia completamente por su ID.
  Future<void> deleteSubject(String userEmail, String subjectId) async {
    final subjects = await getSubjects(userEmail);
    subjects.removeWhere((s) => s.id == subjectId);
    await saveSubjects(userEmail, subjects);
  }

  // --- Estudiantes ---
  
  /// Agrega un nuevo estudiante a una materia específica y actualiza la lista.
  Future<void> addStudent(String userEmail, String subjectId, Student student) async {
    final subjects = await getSubjects(userEmail);
    final index = subjects.indexWhere((s) => s.id == subjectId);
    if (index != -1) {
      final newStudent = student.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
      final List<Student> updatedStudents = List.from(subjects[index].students)..add(newStudent);
      subjects[index] = subjects[index].copyWith(students: updatedStudents);
      await saveSubjects(userEmail, subjects);
    }
  }

  /// Elimina un estudiante específico de una materia.
  Future<void> deleteStudent(String userEmail, String subjectId, String studentId) async {
    final subjects = await getSubjects(userEmail);
    final index = subjects.indexWhere((s) => s.id == subjectId);
    if (index != -1) {
      final List<Student> updatedStudents = List.from(subjects[index].students);
      updatedStudents.removeWhere((st) => st.id == studentId);
      subjects[index] = subjects[index].copyWith(students: updatedStudents);
      await saveSubjects(userEmail, subjects);
    }
  }

  /// Actualiza los datos de perfil de un estudiante dentro de una materia específica.
  Future<void> updateStudentInSubject(String userEmail, String subjectId, Student student) async {
    final subjects = await getSubjects(userEmail);
    final sIndex = subjects.indexWhere((s) => s.id == subjectId);
    if (sIndex != -1) {
      final List<Student> updatedStudents = List.from(subjects[sIndex].students);
      final stIndex = updatedStudents.indexWhere((st) => st.id == student.id);
      if (stIndex != -1) {
        updatedStudents[stIndex] = student;
        subjects[sIndex] = subjects[sIndex].copyWith(students: updatedStudents);
        await saveSubjects(userEmail, subjects);
      }
    }
  }

  // --- Eventos de Comportamiento ---
  
  /// Añade un nuevo registro de comportamiento (evento) a un estudiante específico.
  /// También actualiza sus puntos totales y la puntuación de la dimensión (habilidad) relacionada.
  Future<void> addBehaviorEvent(String userEmail, String subjectId, String studentId, BehaviorEvent event) async {
    final subjects = await getSubjects(userEmail);
    final sIndex = subjects.indexWhere((s) => s.id == subjectId);
    if (sIndex != -1) {
      final List<Student> updatedStudents = List.from(subjects[sIndex].students);
      final stIndex = updatedStudents.indexWhere((st) => st.id == studentId);
      
      if (stIndex != -1) {
        final student = updatedStudents[stIndex];
        
        // Actualiza el puntaje total
        final newTotalPoints = student.totalPoints + event.points;
        
        // Actualiza el acumulado específico de la dimensión (ej. Trabajo en equipo: +1)
        final newDimensions = Map<String, int>.from(student.dimensionScores);
        newDimensions[event.dimension] = (newDimensions[event.dimension] ?? 0) + event.points;
        
        // Agrega el evento a la lista de recientes (manteniendo un límite de los últimos 50)
        final newEvents = List<BehaviorEvent>.from(student.recentEvents)..insert(0, event);
        if (newEvents.length > 50) newEvents.removeLast();

        updatedStudents[stIndex] = student.copyWith(
          totalPoints: newTotalPoints,
          dimensionScores: newDimensions,
          recentEvents: newEvents,
        );

        subjects[sIndex] = subjects[sIndex].copyWith(students: updatedStudents);
        await saveSubjects(userEmail, subjects);
      }
    }
  }

  // --- Perfil de Usuario ---
  
  /// Guarda preferencias o información adicional del perfil del usuario (docente).
  Future<void> saveUserProfile(String userEmail, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_getScopedKey(userEmail, _userProfileKey), jsonEncode(data));
  }

  /// Recupera la información del perfil del usuario (docente).
  Future<Map<String, dynamic>?> getUserProfile(String userEmail) async {
    final prefs = await SharedPreferences.getInstance();
    final String? userJson = prefs.getString(_getScopedKey(userEmail, _userProfileKey));
    if (userJson == null) return null;
    return jsonDecode(userJson);
  }

  // --- Reportes (Registros PDF) ---
  
  /// Clave base para almacenar el historial de reportes generados.
  static const String _reportsKey = 'educonduct_reports';

  /// Guarda el registro (metadatos y ruta) de un PDF recién generado.
  Future<void> saveReportRecord(String userEmail, Map<String, dynamic> report) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getScopedKey(userEmail, _reportsKey);
    final String? reportsJson = prefs.getString(key);
    List<dynamic> reports = reportsJson != null ? jsonDecode(reportsJson) : [];
    
    reports.add({
      ...report,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    await prefs.setString(key, jsonEncode(reports));
  }

  /// Obtiene la lista de reportes previamente generados por el usuario.
  Future<List<Map<String, dynamic>>> getReportRecords(String userEmail) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getScopedKey(userEmail, _reportsKey);
    final String? reportsJson = prefs.getString(key);
    if (reportsJson == null) return [];
    
    final List<dynamic> decoded = jsonDecode(reportsJson);
    return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  /// Elimina el registro de un reporte utilizando su ruta de archivo como identificador.
  Future<void> deleteReportRecord(String userEmail, String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getScopedKey(userEmail, _reportsKey);
    final String? reportsJson = prefs.getString(key);
    if (reportsJson == null) return;
    
    List<dynamic> reports = jsonDecode(reportsJson);
    reports.removeWhere((item) => item['path'] == filePath);
    await prefs.setString(key, jsonEncode(reports));
  }

  /// Borra todos los datos, clases, perfil y reportes correspondientes a un usuario.
  Future<void> clearAllData(String userEmail) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_getScopedKey(userEmail, _subjectsKey));
    await prefs.remove(_getScopedKey(userEmail, _userProfileKey));
    await prefs.remove(_getScopedKey(userEmail, _reportsKey));
  }
}
