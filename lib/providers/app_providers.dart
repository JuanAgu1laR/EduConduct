import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subject.dart';
import '../models/student.dart';
import '../services/database_service.dart';

/// Proveedor de estado simple (StateProvider) para almacenar el email del usuario logueado.
/// Si su valor es nulo, significa que no hay sesión activa.
final authStateProvider = StateProvider<String?>((ref) => null);

/// Clase notificadora que maneja el estado global de la lista de materias (clases).
/// Se encarga de la lógica de negocio y de sincronizar el estado de la UI con la base de datos local.
class SubjectsNotifier extends Notifier<List<Subject>> {
  final _db = DatabaseService();

  /// Inicializa el estado del proveedor. Si hay una sesión activa, 
  /// procede a cargar los datos desde la base de datos. Retorna inicialmente una lista vacía.
  @override
  List<Subject> build() {
    final email = ref.watch(authStateProvider);
    if (email != null) {
      _loadInitialData(email);
    }
    return [];
  }

  /// Carga asíncronamente las materias del usuario activo desde [DatabaseService]
  /// y actualiza el estado, lo que provocará que la UI se redibuje donde sea necesario.
  Future<void> _loadInitialData(String email) async {
    final subjects = await _db.getSubjects(email);
    state = subjects;
  }

  /// Agrega una nueva materia tanto en la base de datos como en el estado de la UI.
  Future<void> addSubject(Subject subject) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;
    await _db.addSubject(email, subject);
    await _loadInitialData(email); // Recarga los datos actualizados
  }

  /// Actualiza los detalles de una materia existente.
  /// Optimiza la actualización del estado reemplazando únicamente la materia modificada en memoria.
  Future<void> updateSubject(Subject updatedSubject) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;
    await _db.updateSubject(email, updatedSubject);
    state = [
      for (final subject in state)
        if (subject.id == updatedSubject.id) updatedSubject else subject,
    ];
  }

  /// Elimina una materia completamente y refresca la lista.
  Future<void> deleteSubject(String subjectId) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;
    await _db.deleteSubject(email, subjectId);
    await _loadInitialData(email);
  }

  /// Inscribe (agrega) un nuevo estudiante a una materia específica.
  Future<void> addStudentToSubject(String subjectId, Student student) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;
    await _db.addStudent(email, subjectId, student);
    await _loadInitialData(email);
  }

  /// Elimina a un estudiante de una materia.
  Future<void> deleteStudentFromSubject(String subjectId, String studentId) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;
    await _db.deleteStudent(email, subjectId, studentId);
    await _loadInitialData(email);
  }

  /// Actualiza la información de un estudiante dentro de una materia.
  /// Reconstruye el estado de forma inmutable para garantizar la reactividad de Riverpod.
  Future<void> updateStudentInSubject(String subjectId, Student updatedStudent) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;
    await _db.updateStudentInSubject(email, subjectId, updatedStudent);
    state = [
      for (final subject in state)
        if (subject.id == subjectId)
          subject.copyWith(
            students: [
              for (final student in subject.students)
                if (student.id == updatedStudent.id) updatedStudent else student,
            ],
          )
        else
          subject,
    ];
  }
}

/// Proveedor global para inyectar y observar la lista de materias y su notificador asociado en cualquier widget.
final subjectsProvider = NotifierProvider<SubjectsNotifier, List<Subject>>(
  () => SubjectsNotifier(),
);
