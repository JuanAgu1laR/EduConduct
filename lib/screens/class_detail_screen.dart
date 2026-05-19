import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:printing/printing.dart';
import '../providers/app_providers.dart';
import '../models/subject.dart';
import '../models/student.dart';
import '../models/behavior_event.dart';
import '../services/pdf_service.dart';
import 'class_form_screen.dart';
import 'student_form_screen.dart';
import 'student_profile_screen.dart';
import '../widgets/behavior_evaluation_sheet.dart';

/// Pantalla de detalle de una clase específica.
/// Proporciona dos pestañas: 
/// 1. Lista/Grid de Alumnos (con acceso a evaluación rápida y perfiles).
/// 2. Estadísticas de la clase (ranking de mejores y peores desempeños).
class ClassDetailScreen extends ConsumerStatefulWidget {
  /// Materia seleccionada que se va a visualizar.
  final Subject subject;

  const ClassDetailScreen({super.key, required this.subject});

  @override
  ConsumerState<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends ConsumerState<ClassDetailScreen> with SingleTickerProviderStateMixin {
  /// Define si la lista de alumnos se renderiza como Grid (cuadrícula) o ListView (lista).
  bool _isGridView = false;
  
  /// Clave única para guardar en memoria caché las preferencias de vista de esta clase en particular.
  late String _prefKey;
  
  /// Referencia local a la materia actual, actualizada por Riverpod.
  late Subject _currentSubject;
  
  /// Controlador para la navegación entre la pestaña de Alumnos y Estadísticas.
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _prefKey = 'layout_pref_${widget.subject.id}';
    _loadPreference(); // Carga la preferencia guardada de lista/cuadrícula
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Recupera la preferencia visual (Grid o List) desde [SharedPreferences].
  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isGridView = prefs.getBool(_prefKey) ?? false;
    });
  }

  /// Alterna entre vista de cuadrícula y de lista, guardando la nueva preferencia.
  Future<void> _toggleView() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isGridView = !_isGridView;
      prefs.setBool(_prefKey, _isGridView);
    });
  }

  /// Renderiza dinámicamente el avatar del estudiante: Inicial, foto local o ícono predefinido.
  Widget _buildStudentAvatar(Student student, double radius) {
    if (student.avatarUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _currentSubject.themeColor.withOpacity(0.2),
        foregroundColor: _currentSubject.themeColor,
        child: Text(
          student.name.substring(0, 1).toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: radius * 0.75),
        ),
      );
    } else if (student.avatarUrl.startsWith('file://')) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(student.avatarUrl.replaceFirst('file://', ''))),
      );
    } else {
      IconData iconData = Icons.person;
      Color iconBgColor = _currentSubject.themeColor;
      if (student.avatarUrl == 'dinosaur') { iconData = Icons.pets; iconBgColor = Colors.green; }
      else if (student.avatarUrl == 'lion') { iconData = Icons.cruelty_free; iconBgColor = Colors.orange; }
      else if (student.avatarUrl == 'flower') { iconData = Icons.local_florist; iconBgColor = Colors.pink; }
      else if (student.avatarUrl == 'dice') { iconData = Icons.casino; iconBgColor = Colors.blue; }

      return CircleAvatar(
        radius: radius,
        backgroundColor: iconBgColor,
        foregroundColor: Colors.white,
        child: Icon(iconData, size: radius * 1.2),
      );
    }
  }

  /// Inicia el flujo de evaluación (Bottom Sheet) para un estudiante específico.
  /// Si se oprime "Siguiente", avanza iterativamente al próximo estudiante de la lista.
  Future<void> _evaluateStudent(Student student, Subject currentSubject) async {
    // Ordena los estudiantes alfabéticamente para mantener consistencia.
    final students = List<Student>.from(currentSubject.students)..sort((a, b) => a.name.compareTo(b.name));
    int currentIndex = students.indexWhere((s) => s.id == student.id);

    while (currentIndex != -1 && currentIndex < students.length) {
      final currentStudent = students[currentIndex];
      final bool hasNext = currentIndex < students.length - 1;

      // Despliega la hoja de evaluación (Lupa)
      final bool? goToNext = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => BehaviorEvaluationSheet(
          student: currentStudent,
          hasNext: hasNext,
          onNextPressed: () => Navigator.pop(context, true),
          onEventAdded: (BehaviorEvent event) => _handleEvaluationUpdate(currentStudent.id, event, currentSubject.id),
        ),
      );

      // Si el bottom sheet retorna true, avanza al siguiente; sino rompe el bucle.
      if (goToNext == true) {
        currentIndex++;
      } else {
        break;
      }
    }
  }

  /// Navega al perfil completo de un alumno.
  Future<void> _viewStudentProfile(Student student) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentProfileScreen(
          student: student,
          subject: _currentSubject,
        ),
      ),
    );
  }

  /// Construye la vista de alumnos en formato de lista vertical.
  Widget _buildListView(List<Student> students, Subject currentSubject) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: students.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final student = students[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          leading: _buildStudentAvatar(student, 20),
          title: Text(
            student.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: student.totalPoints >= 0 ? Colors.green : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${student.totalPoints} puntos',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: student.totalPoints >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.search),
            color: currentSubject.themeColor,
            onPressed: () => _evaluateStudent(student, currentSubject),
          ),
          onTap: () => _viewStudentProfile(student),
        );
      },
    );
  }

  /// Construye la vista de alumnos en formato de cuadrícula (Grid).
  Widget _buildGridView(List<Student> students, Subject currentSubject) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Dos columnas
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _viewStudentProfile(student),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStudentAvatar(student, 32),
                  const SizedBox(height: 8),
                  Text(
                    student.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  // Insignia de puntos en grid
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: student.totalPoints >= 0 ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${student.totalPoints} puntos',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: student.totalPoints >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  IconButton(
                    icon: const Icon(Icons.search, size: 24),
                    color: currentSubject.themeColor,
                    onPressed: () => _evaluateStudent(student, currentSubject),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Pantalla de estadísticas de la clase.
  /// Muestra el "Top 5" y los "5 peores" estudiantes basado en puntaje total.
  Widget _buildStatisticsView(Subject subject) {
    // Clona y ordena la lista de estudiantes por puntaje (mayor a menor)
    final students = List<Student>.from(subject.students)..sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
    
    // Top 5
    final topStudents = students.take(5).toList();
    // Bottom 5 (invierte la lista y toma los primeros 5)
    final bottomStudents = List<Student>.from(students.reversed).take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top 5 Estudiantes (Positivos)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // Mapeo del Top 5
          ...topStudents.asMap().entries.map((entry) {
            final index = entry.key;
            final student = entry.value;
            return Card(
              elevation: 0,
              color: Colors.green.withOpacity(0.05),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green.withOpacity(0.2),
                  child: Text('#${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                ),
                title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${student.totalPoints} puntos', style: const TextStyle(color: Colors.green)),
              ),
            );
          }).toList(),
          const SizedBox(height: 32),
          const Text('Alumnos que necesitan mejorar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // Mapeo del Bottom 5
          ...bottomStudents.asMap().entries.map((entry) {
            final index = entry.key;
            final student = entry.value;
            return Card(
              elevation: 0,
              color: Colors.red.withOpacity(0.05),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.red.withOpacity(0.2),
                  child: Text('#${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                ),
                title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${student.totalPoints} puntos', style: const TextStyle(color: Colors.red)),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Invoca [PdfService] para generar un PDF con todos los reportes individuales
  /// de cada estudiante en un solo documento consolidado.
  Future<void> _generateSummaryReport() async {
    final pdfBytes = await PdfService.generateClassSummaryReport(_currentSubject);
    final userEmail = ref.read(authStateProvider);
    if (userEmail != null) {
      // Guarda silenciosamente el reporte en el almacenamiento local para persistencia
      await PdfService.saveReportToDisk(
        pdfBytes, 
        'Resumen_${_currentSubject.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf', 
        userEmail, 
        'class'
      );
    }
    // Lanza la interfaz nativa de impresión/compartición
    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }

  /// Función para eliminar permanentemente la clase actual.
  Future<void> _deleteClass() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar clase?'),
        content: const Text('¿Estás seguro de que deseas eliminar la clase? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(subjectsProvider.notifier).deleteSubject(_currentSubject.id);
      if (mounted) Navigator.pop(context); // Regresa al Dashboard
    }
  }

  @override
  Widget build(BuildContext context) {
    // Escucha activamente la clase desde Riverpod para reflejar cualquier cambio en los alumnos de inmediato
    final subjects = ref.watch(subjectsProvider);
    final currentSubject = subjects.firstWhere(
      (s) => s.id == widget.subject.id,
      orElse: () => widget.subject,
    );
    _currentSubject = currentSubject;
    // Pre-ordena a todos los estudiantes alfabéticamente
    final sortedStudents = List<Student>.from(currentSubject.students)..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(
        title: Text(currentSubject.name),
        backgroundColor: currentSubject.themeColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Alumnos'), Tab(text: 'Estadísticas')],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
        ),
        actions: [
          // Editar Clase
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ClassFormScreen(subject: currentSubject))),
          ),
          // Cambiar Vista (Grid/List)
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: _toggleView,
          ),
          // Menú Más opciones (PDF / Borrar)
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'summary') _generateSummaryReport();
              if (value == 'delete') _deleteClass();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'summary', child: Text('Generar reportes de alumnos')),
              const PopupMenuItem(value: 'delete', child: Text('Eliminar clase', style: TextStyle(color: Colors.red))),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
          // Pestaña 1: Lista de Alumnos
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16.0),
                color: _currentSubject.themeColor.withOpacity(0.1),
                child: Row(
                  children: [
                    Expanded(child: Text('${_currentSubject.section} • ${_currentSubject.students.length} alumnos', style: const TextStyle(fontWeight: FontWeight.bold))),
                    FilledButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => StudentFormScreen(subject: _currentSubject))),
                      icon: const Icon(Icons.add),
                      label: const Text('Añadir'),
                      style: FilledButton.styleFrom(backgroundColor: _currentSubject.themeColor),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _isGridView ? _buildGridView(sortedStudents, currentSubject) : _buildListView(sortedStudents, currentSubject),
                ),
              ),
            ],
          ),
          // Pestaña 2: Estadísticas
          _buildStatisticsView(currentSubject),
        ],
      ),
    ),
      // Botón flotante para Iniciar Evaluación Continua (Comienza desde el primer alumno)
      floatingActionButton: FloatingActionButton(
        onPressed: () => _evaluateAllStudents(currentSubject),
        backgroundColor: Colors.white,
        foregroundColor: _currentSubject.themeColor,
        child: const Icon(Icons.search, size: 32),
      ),
    );
  }

  /// Función especial que arranca la evaluación continua desde el primer alumno de la lista.
  Future<void> _evaluateAllStudents(Subject currentSubject) async {
    final sortedStudents = List<Student>.from(currentSubject.students)..sort((a, b) => a.name.compareTo(b.name));
    for (int i = 0; i < sortedStudents.length; i++) {
      final student = sortedStudents[i];
      final bool? goToNext = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => BehaviorEvaluationSheet(
          student: student,
          hasNext: i < sortedStudents.length - 1,
          onNextPressed: () => Navigator.pop(context, true),
          onEventAdded: (BehaviorEvent event) => _handleEvaluationUpdate(student.id, event, currentSubject.id),
        ),
      );
      if (goToNext != true) break; // Termina la evaluación si el usuario oprime "Cerrar" en lugar de "Siguiente"
    }
  }

  /// Recibe un nuevo evento (positivo/negativo) y recalcula la data del estudiante en Riverpod.
  void _handleEvaluationUpdate(String studentId, BehaviorEvent event, String subjectId) {
    final subjects = ref.read(subjectsProvider);
    final subject = subjects.firstWhere((s) => s.id == subjectId);
    final student = subject.students.firstWhere((s) => s.id == studentId);

    // Añade el evento al principio del historial reciente
    final updatedEvents = List<BehaviorEvent>.from(student.recentEvents)..insert(0, event);
    // Ajusta los puntajes de las dimensiones SEL
    final updatedScores = Map<String, int>.from(student.dimensionScores);
    updatedScores[event.dimension] = (updatedScores[event.dimension] ?? 0) + event.points;

    // Crea la copia inmutable
    final updatedStudent = student.copyWith(
      totalPoints: student.totalPoints + event.points,
      recentEvents: updatedEvents,
      dimensionScores: updatedScores,
    );

    // Actualiza en el provider global
    ref.read(subjectsProvider.notifier).updateStudentInSubject(subjectId, updatedStudent);
  }
}
