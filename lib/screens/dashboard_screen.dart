import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../widgets/subject_card.dart';
import 'class_detail_screen.dart';

/// Pantalla inicial mostrada después de iniciar sesión.
/// Renderiza una cuadrícula (grid) con todas las materias/clases que el profesor ha creado.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Calcula cuántas columnas mostrar basado en el ancho de la pantalla,
    // garantizando un diseño responsive para celulares y tablets.
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 800 ? 3 : (screenWidth > 600 ? 2 : 1);

    // Observa el estado global de materias. 
    // Si la base de datos se actualiza, la UI se redibuja automáticamente.
    final subjects = ref.watch(subjectsProvider);

    // Estado vacío (Empty State): se muestra si el usuario no tiene ninguna materia registrada.
    if (subjects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_outlined, size: 100, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'Crea tu primera clase',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Toca el botón + para comenzar',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    // Cuadrícula que muestra todas las tarjetas de materias creadas.
    return GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 1.5,
        ),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return SubjectCard(
            subject: subject,
            onTap: () {
              // Navegación hacia el detalle de la clase seleccionada.
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ClassDetailScreen(subject: subject),
                ),
              );
            },
          );
        },
    );
  }
}
