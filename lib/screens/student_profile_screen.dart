import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../models/behavior_event.dart';
import '../services/pdf_service.dart';
import 'student_form_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';

/// Pantalla que visualiza el expediente completo de un alumno.
/// Muestra su avatar, puntaje total, estado USAER, resumen de habilidades SEL 
/// y un historial detallado de comportamientos.
class StudentProfileScreen extends ConsumerStatefulWidget {
  /// Alumno cuyo perfil se está visualizando.
  final Student student;
  
  /// Materia a la que pertenece (para mantener contexto de color y acceso a datos).
  final Subject subject;

  const StudentProfileScreen({
    super.key,
    required this.student,
    required this.subject,
  });

  @override
  ConsumerState<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  /// Copia local reactiva del estado del estudiante.
  late Student _currentStudent;
  
  /// Fecha seleccionada para filtrar el historial de comportamientos. Si es nulo, muestra todos.
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _currentStudent = widget.student;
  }

  /// Función para eliminar permanentemente a este alumno de la clase.
  Future<void> _deleteStudent() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar alumno?'),
        content: Text('¿Estás seguro de que deseas eliminar a ${_currentStudent.name} de esta clase?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(subjectsProvider.notifier).deleteStudentFromSubject(widget.subject.id, _currentStudent.id);
      if (mounted) Navigator.pop(context, true); // Retorna a la pantalla anterior
    }
  }

  /// Función para eliminar un evento específico del historial del alumno.
  /// Recalcula automáticamente los puntajes (SEL y Totales) revirtiendo el impacto del evento.
  Future<void> _deleteEvent(BehaviorEvent event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar comportamiento?'),
        content: const Text('¿Deseas eliminar este registro? Se ajustarán los puntos del alumno.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      // 1. Remueve el evento de la lista reciente.
      final updatedEvents = List<BehaviorEvent>.from(_currentStudent.recentEvents)..removeWhere((e) => e.id == event.id);
      
      // 2. Revierte el puntaje en la dimensión SEL correspondiente.
      final updatedScores = Map<String, int>.from(_currentStudent.dimensionScores);
      updatedScores[event.dimension] = (updatedScores[event.dimension] ?? 0) - event.points;
      
      // 3. Clona el alumno con los nuevos datos (incluyendo el puntaje total recalculado).
      final updatedStudent = _currentStudent.copyWith(
        totalPoints: _currentStudent.totalPoints - event.points,
        recentEvents: updatedEvents,
        dimensionScores: updatedScores,
      );

      // 4. Actualiza globalmente a través de Riverpod y localmente para la UI.
      await ref.read(subjectsProvider.notifier).updateStudentInSubject(widget.subject.id, updatedStudent);
      setState(() => _currentStudent = updatedStudent);
    }
  }

  /// Abre un calendario nativo para filtrar el historial de comportamientos por día.
  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  /// Construye el widget visual del Avatar. 
  /// Soporta: Iniciales (fallback), imágenes locales y avatares predefinidos (íconos).
  Widget _buildAvatar(double radius) {
    if (_currentStudent.avatarUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: widget.subject.themeColor.withOpacity(0.2),
        foregroundColor: widget.subject.themeColor,
        child: Text(
          _currentStudent.name.substring(0, 1).toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: radius * 0.75),
        ),
      );
    } else if (_currentStudent.avatarUrl.startsWith('file://')) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(_currentStudent.avatarUrl.replaceFirst('file://', ''))),
      );
    } else {
      IconData iconData = Icons.person;
      Color iconBgColor = widget.subject.themeColor;
      
      // Asignación de colores e íconos para avatares predefinidos
      if (_currentStudent.avatarUrl == 'dinosaur') { iconData = Icons.pets; iconBgColor = Colors.green; }
      else if (_currentStudent.avatarUrl == 'lion') { iconData = Icons.cruelty_free; iconBgColor = Colors.orange; }
      else if (_currentStudent.avatarUrl == 'flower') { iconData = Icons.local_florist; iconBgColor = Colors.pink; }
      else if (_currentStudent.avatarUrl == 'dice') { iconData = Icons.casino; iconBgColor = Colors.blue; }

      return CircleAvatar(
        radius: radius,
        backgroundColor: iconBgColor,
        foregroundColor: Colors.white,
        child: Icon(iconData, size: radius * 1.2),
      );
    }
  }

  /// Construye la tarjeta que muestra el resumen de puntajes por Dimensión SEL.
  /// Incluye barras de progreso proporcionales a los puntos.
  Widget _buildDimensionsCard() {
    if (_currentStudent.dimensionScores.isEmpty) {
      return const Card(
        margin: EdgeInsets.all(16),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'Aún no hay datos de comportamiento.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Habilidades SEL / PBIS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ..._currentStudent.dimensionScores.entries.map((entry) {
              final dimension = entry.key;
              final score = entry.value;
              final isPositive = score >= 0;
              final color = isPositive ? Colors.green : Colors.red;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    // Nombre de la dimensión
                    Expanded(
                      flex: 2,
                      child: Text(dimension, style: const TextStyle(fontWeight: FontWeight.w500)),
                    ),
                    // Barra de progreso visual
                    Expanded(
                      flex: 3,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              // El ancho máximo asume 10 puntos, si pasa de 10 se estanca en 1.0 (100%)
                              double widthFactor = (score.abs() / 10).clamp(0.0, 1.0);
                              return Container(
                                height: 12,
                                width: constraints.maxWidth * widthFactor,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Etiqueta del puntaje (+1, -2, etc)
                    Text(
                      isPositive ? '+$score' : '$score',
                      style: TextStyle(fontWeight: FontWeight.bold, color: color),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  /// Construye la lista del historial de eventos.
  /// Agrupa los eventos por fecha (Hoy, Ayer, 12/05/2023).
  Widget _buildHistoryList() {
    var events = _currentStudent.recentEvents;
    
    // Si hay un filtro de fecha activo, aplica el filtro
    if (_selectedDate != null) {
      events = events.where((e) => 
        e.timestamp.year == _selectedDate!.year && 
        e.timestamp.month == _selectedDate!.month && 
        e.timestamp.day == _selectedDate!.day
      ).toList();
    }

    if (events.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            'No hay historial para esta fecha.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // Agrupa cronológicamente
    final groupedEvents = _groupEventsByDate(events);
    final dates = groupedEvents.keys.toList();

    return Column(
      children: dates.map((date) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera de fecha
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                _getDateLabel(date),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ),
            // Lista de eventos ocurridos ese día
            ...groupedEvents[date]!.map((event) {
              final isPositive = event.points >= 0;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isPositive ? Colors.green.shade100 : Colors.red.shade100,
                  child: Icon(
                    isPositive ? Icons.thumb_up : Icons.warning_amber,
                    color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
                    size: 20,
                  ),
                ),
                title: Text(event.description),
                subtitle: Text(event.dimension),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Insignia del puntaje
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPositive ? Colors.green.shade100 : Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isPositive ? '+${event.points}' : '${event.points}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isPositive ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ),
                    // Botón para eliminar el registro
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                      onPressed: () => _deleteEvent(event),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        );
      }).toList(),
    );
  }

  /// Utilidad para agrupar una lista plana de eventos en un mapa indexado por fecha (YYYY-MM-DD).
  Map<String, List<BehaviorEvent>> _groupEventsByDate(List<BehaviorEvent> events) {
    Map<String, List<BehaviorEvent>> grouped = {};
    for (var event in events) {
      String dateKey = '${event.timestamp.year}-${event.timestamp.month}-${event.timestamp.day}';
      if (grouped[dateKey] == null) grouped[dateKey] = [];
      grouped[dateKey]!.add(event);
    }
    return grouped;
  }

  /// Transforma una llave de fecha YYYY-MM-DD en texto amigable ("Hoy", "Ayer" o la fecha).
  String _getDateLabel(String dateKey) {
    final now = DateTime.now();
    final parts = dateKey.split('-');
    final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Hoy';
    }
    
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return 'Ayer';
    }
    
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    // Escucha cambios globales para mantener la UI sincronizada si ocurren 
    // ediciones en StudentFormScreen o BehaviorEvaluationSheet.
    final subjects = ref.watch(subjectsProvider);
    final subject = subjects.firstWhere((s) => s.id == widget.subject.id);
    final student = subject.students.firstWhere((s) => s.id == widget.student.id, orElse: () => widget.student);
    _currentStudent = student;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil del Alumno'),
        backgroundColor: widget.subject.themeColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              // Navega a la pantalla de edición
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StudentFormScreen(
                    subject: widget.subject,
                    student: _currentStudent,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _deleteStudent,
          ),
        ],
      ),
      // Botón Flotante (FAB) dedicado a la generación del Reporte PDF
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // 1. Genera los bytes del documento usando PdfService.
          final pdfBytes = await PdfService.generateStudentReport(_currentStudent, widget.subject);
          
          // 2. Guarda metadatos en la base de datos si hay usuario activo.
          final userEmail = ref.read(authStateProvider);
          if (userEmail != null) {
            await PdfService.saveReportToDisk(
              pdfBytes, 
              'Reporte_${_currentStudent.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf', 
              userEmail, 
              'student'
            );
          }
          
          // 3. Invoca la interfaz nativa del OS para Vista Previa / Compartir / Imprimir.
          await Printing.layoutPdf(
            onLayout: (format) async => pdfBytes,
            name: 'Reporte_${_currentStudent.name.replaceAll(' ', '_')}.pdf',
          );
        },
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('Generar Reporte'),
        backgroundColor: widget.subject.themeColor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
            // Cabecera colorida del perfil
            Container(
              width: double.infinity,
              color: widget.subject.themeColor,
              padding: const EdgeInsets.only(bottom: 32, top: 16),
              child: Column(
                children: [
                  _buildAvatar(48),
                  const SizedBox(height: 16),
                  Text(
                    _currentStudent.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      Text(
                        '${_currentStudent.totalPoints} Puntos Totales',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      // Etiqueta indicadora de USAER
                      if (_currentStudent.isUsaer) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'USAER',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.orangeAccent,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Tarjeta de alerta: Condiciones de Salud (visible solo si aplica)
            if (_currentStudent.healthCondition.isNotEmpty && _currentStudent.healthCondition != 'Ninguna')
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.orange.withOpacity(0.15) 
                      : Colors.orange.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Colors.orange.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.medical_information, 
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? Colors.orangeAccent 
                          : Colors.orange.shade800
                    ),
                    title: const Text('Condiciones de Salud'),
                    subtitle: Text(_currentStudent.healthCondition),
                  ),
                ),
              ),

            // Resumen de SEL
            _buildDimensionsCard(),

            // Controles para el Historial (Título + Calendario)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                children: [
                  const Text(
                    'Historial Reciente',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  // Botón para limpiar filtro de fecha si está activo
                  if (_selectedDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () => setState(() => _selectedDate = null),
                    ),
                  // Botón para abrir el DatePicker
                  IconButton(
                    icon: Icon(Icons.calendar_today, size: 20, color: _selectedDate != null ? widget.subject.themeColor : null),
                    onPressed: _selectDate,
                  ),
                ],
              ),
            ),
            
            // Lista renderizada del Historial
            _buildHistoryList(),
            
            // Espacio final para evitar que el FAB obstruya contenido
            const SizedBox(height: 100),
          ],
        ),
      ),
    ),
  );
}
}
