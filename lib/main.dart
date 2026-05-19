import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';

/// Punto de entrada principal de la aplicación.
void main() async {
  // Asegura que los bindings de Flutter estén inicializados antes de ejecutar código asíncrono.
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Inicializa Firebase con las opciones predeterminadas para la plataforma actual.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Captura y muestra un error si Firebase no está configurado correctamente.
    debugPrint("Firebase initialization failed: $e. Por favor configura Firebase usando flutterfire configure.");
  }
  
  // Inicializa el servicio de notificaciones locales.
  await NotificationService.initialize();
  
  // Ejecuta la aplicación envuelta en un ProviderScope para habilitar Riverpod.
  runApp(const ProviderScope(child: StudentBehaviorApp()));
}

/// Notificador de estado global para controlar el tema (Claro/Oscuro/Sistema).
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);

/// Clase principal de la aplicación que define la configuración y temas globales.
class StudentBehaviorApp extends StatelessWidget {
  const StudentBehaviorApp({super.key});

  /// Esquema de colores por defecto para el modo claro.
  static final _defaultLightColorScheme = ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.light,
  );

  /// Esquema de colores por defecto para el modo oscuro.
  static final _defaultDarkColorScheme = ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    // Escucha cambios en themeNotifier para actualizar la UI dinámicamente cuando el usuario cambia el tema.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'EduConduct',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          // Definición del tema claro usando Material 3 y fuente Quicksand.
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: _defaultLightColorScheme,
            textTheme: GoogleFonts.quicksandTextTheme(
              ThemeData.light().textTheme,
            ),
          ),
          // Definición del tema oscuro usando Material 3 y fuente Quicksand adaptada.
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: _defaultDarkColorScheme,
            textTheme: GoogleFonts.quicksandTextTheme(
              ThemeData.dark().textTheme,
            ).apply(
              bodyColor: _defaultDarkColorScheme.onSurface,
              displayColor: _defaultDarkColorScheme.onSurface,
            ),
          ),
          // La pantalla inicial de la aplicación es el SplashScreen.
          home: const SplashScreen(),
        );
      },
    );
  }
}

