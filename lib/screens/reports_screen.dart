import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_providers.dart';
import '../services/database_service.dart';
import 'settings_screen.dart';

/// Pantalla que muestra el historial de todos los reportes PDF generados.
/// Está dividida en dos pestañas (Tabs): Reportes de Clase y Reportes de Alumnos.
class ReportsScreen extends ConsumerStatefulWidget {
  /// Controlador de pestañas (inyectado desde [MainScreen]) para cambiar entre vistas.
  final TabController tabController;
  
  const ReportsScreen({super.key, required this.tabController});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  /// Lista interna que almacena los metadatos de los reportes.
  List<Map<String, dynamic>> _reports = [];
  
  /// Indicador de carga activo mientras se leen los datos de la base local.
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  /// Carga el registro histórico de reportes del usuario activo usando [DatabaseService].
  Future<void> _loadReports() async {
    final email = ref.read(authStateProvider);
    if (email != null) {
      final reports = await DatabaseService().getReportRecords(email);
      setState(() {
        // Invierte la lista para mostrar los reportes más recientes primero.
        _reports = reports.reversed.toList();
        _isLoading = false;
      });
    }
  }

  /// Borra un reporte de forma permanente, tanto su registro en la base de datos 
  /// como el archivo físico (PDF) en el sistema del dispositivo.
  Future<void> _deleteReport(Map<String, dynamic> report) async {
    final email = ref.read(authStateProvider);
    if (email == null) return;

    // Solicita confirmación al usuario antes de borrar.
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar reporte?'),
        content: const Text('¿Estás seguro de que deseas eliminar este archivo permanentemente?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    // Si confirma, procede con la eliminación de archivo e índice.
    if (confirm == true) {
      final file = File(report['path']);
      if (await file.exists()) {
        await file.delete();
      }
      await DatabaseService().deleteReportRecord(email, report['path']);
      _loadReports(); // Refresca la lista visualmente tras borrar.
    }
  }

  /// Despliega el menú nativo del sistema operativo para compartir o imprimir el PDF.
  void _shareReport(String path) {
    Share.shareXFiles([XFile(path)], text: 'Reporte de EduConduct');
  }

  /// Construye una lista desplazable (ListView) que filtra los reportes 
  /// dependiendo de si la pestaña activa es de 'clase' (class) o de 'alumno' (student).
  Widget _buildReportList(String type) {
    // Filtra según el 'type' guardado al crear el PDF.
    final filteredReports = _reports.where((r) => r['type'] == type).toList();

    // Estado vacío visual.
    if (filteredReports.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.picture_as_pdf_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('No hay reportes de ${type == 'class' ? 'clase' : 'alumnos'} generados', style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // Lista de reportes generados.
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: filteredReports.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final report = filteredReports[index];
        final date = DateTime.parse(report['timestamp']);
        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.redAccent,
            child: Icon(Icons.picture_as_pdf, color: Colors.white),
          ),
          title: Text(report['title'], maxLines: 1, overflow: TextOverflow.ellipsis),
          // Formatea la fecha y hora.
          subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(date)),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'share') _shareReport(report['path']);
              if (value == 'delete') _deleteReport(report);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'share', child: Row(children: [Icon(Icons.share), SizedBox(width: 8), Text('Compartir')])),
              const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Eliminar', style: TextStyle(color: Colors.red))])),
            ],
          ),
          // Tocar cualquier parte de la fila abre el menú de compartir.
          onTap: () => _shareReport(report['path']),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading 
      ? const Center(child: CircularProgressIndicator())
      : TabBarView(
          controller: widget.tabController,
          children: [
            _buildReportList('class'),
            _buildReportList('student'),
          ],
        );
  }
}
