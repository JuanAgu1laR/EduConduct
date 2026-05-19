import 'package:flutter/material.dart';
import '../models/subject.dart';

/// Widget visual que representa una materia o grupo de clase en forma de tarjeta (Card).
/// Muestra información general como el nombre de la clase, el grupo, el color de tema, y cantidad de alumnos.
class SubjectCard extends StatelessWidget {
  /// Objeto de modelo [Subject] que contiene la información de la clase a renderizar.
  final Subject subject;
  
  /// Callback ejecutado cuando el usuario toca la tarjeta.
  final VoidCallback onTap;

  /// Constructor del widget [SubjectCard]. Requiere el modelo de la materia y el manejador del toque.
  const SubjectCard({
    super.key,
    required this.subject,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        // Detecta el toque del usuario y dispara el callback.
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sección superior de la tarjeta con el color temático de la materia.
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                color: subject.themeColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subject.section,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            // Sección inferior de la tarjeta con información adicional (alumnos y aula).
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(
                          '${subject.students.length} alumnos',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          subject.room,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.folder_open_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
