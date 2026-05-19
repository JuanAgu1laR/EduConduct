import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/student.dart';
import '../models/subject.dart';
import 'database_service.dart';
import 'package:intl/intl.dart';

/// Servicio dedicado a la generación y almacenamiento de reportes en formato PDF.
class PdfService {
  /// Determina una etiqueta textual basada en los puntos acumulados por un estudiante.
  static String _getBehaviorStatus(int points) {
    if (points >= 10) return 'Excelente';
    if (points >= 0) return 'Buena';
    if (points >= -5) return 'Necesita mejorar';
    return 'Mala';
  }

  /// Guarda el arreglo de bytes de un PDF generado físicamente en el almacenamiento
  /// interno del dispositivo y registra la ruta en la base de datos local.
  static Future<String> saveReportToDisk(Uint8List bytes, String fileName, String userEmail, String type) async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/$fileName';
    final file = File(path);
    await file.writeAsBytes(bytes);
    
    // Guarda el registro histórico en la base de datos para mostrarlo en Reportes
    await DatabaseService().saveReportRecord(userEmail, {
      'title': fileName,
      'path': path,
      'type': type,
    });
    
    return path;
  }

  /// Genera un documento PDF detallado sobre el desempeño individual de un estudiante.
  static Future<Uint8List> generateStudentReport(Student student, Subject subject) async {
    final pdf = pw.Document();
    
    // Corrección: Ordenar el historial de eventos de forma ascendente cronológicamente.
    final sortedEvents = List.from(student.recentEvents)..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            _buildHeader(student, subject),
            pw.SizedBox(height: 20),
            _buildStudentInfo(student),
            pw.SizedBox(height: 20),
            _buildSummary(student),
            pw.SizedBox(height: 20),
            if (student.dimensionScores.isNotEmpty) _buildDimensions(student),
            pw.SizedBox(height: 20),
            if (sortedEvents.isNotEmpty) _buildRecentHistory(sortedEvents),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Genera un documento PDF resumiendo a todos los alumnos de una clase.
  static Future<Uint8List> generateClassSummaryReport(Subject subject) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            pw.Text('Reporte Resumen de Clase', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text('Clase: ${subject.name} - ${subject.section}', style: const pw.TextStyle(fontSize: 18)),
            pw.Text('Fecha: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
            pw.Divider(),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ['Alumno', 'Puntos Totales', 'Estado', 'USAER', 'Condición'],
              data: (List<Student>.from(subject.students)..sort((a, b) => a.name.compareTo(b.name))).map((s) {
                return [
                  s.name,
                  '${s.totalPoints}',
                  _getBehaviorStatus(s.totalPoints),
                  s.isUsaer ? 'Sí' : 'No',
                  s.healthCondition,
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
              rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
              cellAlignment: pw.Alignment.centerLeft,
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Construye la cabecera (título, datos generales) de un reporte PDF.
  static pw.Widget _buildHeader(Student student, Subject subject) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Reporte de Comportamiento Individual', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Text('Alumno: ${student.name}', style: const pw.TextStyle(fontSize: 18)),
        pw.Text('Clase: ${subject.name} - ${subject.section}', style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
        pw.Text('Fecha: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
        pw.Divider(),
      ],
    );
  }

  /// Construye la sección de información médica y de soporte (USAER) del alumno en el PDF.
  static pw.Widget _buildStudentInfo(Student student) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Condición de Salud: ${student.healthCondition}', style: const pw.TextStyle(fontSize: 12)),
            pw.Text('USAER: ${student.isUsaer ? 'Sí' : 'No'}', style: const pw.TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }

  /// Construye el bloque visual de resumen de puntos y estado general.
  static pw.Widget _buildSummary(Student student) {
    final status = _getBehaviorStatus(student.totalPoints);
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Puntos Totales', style: const pw.TextStyle(fontSize: 14)),
              pw.Text('${student.totalPoints}', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: student.totalPoints >= 0 ? PdfColors.green700 : PdfColors.red700)),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Estado General', style: const pw.TextStyle(fontSize: 14)),
              pw.Text(status, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: status == 'Mala' ? PdfColors.red700 : (status == 'Necesita mejorar' ? PdfColors.orange700 : PdfColors.black))),
            ],
          ),
        ],
      ),
    );
  }

  /// Construye el listado que muestra el desglose de puntaje por cada habilidad/dimensión.
  static pw.Widget _buildDimensions(Student student) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Desglose por Habilidades', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        ...student.dimensionScores.entries.map((e) {
          return pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(e.key),
                pw.Text('${e.value > 0 ? '+' : ''}${e.value}', style: pw.TextStyle(color: e.value >= 0 ? PdfColors.green700 : PdfColors.red700, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  /// Construye una tabla detallada con el historial de eventos recientes del alumno.
  static pw.Widget _buildRecentHistory(List<dynamic> events) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Historial Reciente', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          headers: ['Fecha', 'Habilidad', 'Descripción', 'Puntos'],
          data: events.map((e) {
            return [
              DateFormat('dd/MM HH:mm').format(e.timestamp),
              e.dimension,
              e.description,
              '${e.points > 0 ? '+' : ''}${e.points}',
            ];
          }).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
          rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
          cellAlignment: pw.Alignment.centerLeft,
        ),
      ],
    );
  }
}
