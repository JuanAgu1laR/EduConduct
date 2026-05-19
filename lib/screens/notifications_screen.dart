import 'package:flutter/material.dart';

/// Pantalla que visualiza el historial de notificaciones generadas.
/// Actualmente funciona como un "Empty State" (estado vacío) visual, 
/// listo para ser integrado con el sistema de persistencia de alertas en futuras actualizaciones.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
      ),
      // Contenido central mostrando que no hay datos disponibles
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none_outlined, size: 100, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No tienes notificaciones',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aquí aparecerán las alertas de comportamiento',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
