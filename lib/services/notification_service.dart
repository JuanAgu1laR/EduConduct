import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:ui';

/// Servicio encargado de gestionar y mostrar notificaciones locales en el dispositivo.
class NotificationService {
  /// Instancia del plugin de notificaciones locales de Flutter.
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  /// Inicializa el servicio de notificaciones configurando los iconos y permisos base
  /// para la plataforma (actualmente configurado para Android).
  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      // La configuración de iOS se puede agregar aquí en el futuro si es necesario
    );

    await _notificationsPlugin.initialize(initializationSettings);
  }

  /// Muestra una alerta (notificación push local) indicando que un estudiante
  /// necesita atención o ha acumulado demasiadas observaciones negativas.
  static Future<void> showNeedsImprovementAlert(String studentName, String dimension, int recentNegativeCount) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'behavior_alerts',
      'Alertas de Comportamiento',
      channelDescription: 'Notificaciones sobre estudiantes que necesitan mejorar su comportamiento',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      color: const Color(0xFFFF5252), // Rojo
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
        
    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      'Alerta: $studentName necesita atención',
      'Ha acumulado $recentNegativeCount observaciones en "$dimension" hoy.',
      platformChannelSpecifics,
      payload: 'student_profile',
    );
  }
}
