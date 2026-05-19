import 'package:flutter/material.dart';
import '../main.dart';
import '../services/auth_service.dart';
import 'profile_setup_screen.dart';
import 'login_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';

/// Pantalla de ajustes generales de la aplicación.
/// Permite al usuario configurar preferencias globales como el tema (oscuro/claro),
/// así como gestionar opciones de su cuenta (editar perfil, cerrar sesión).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes Generales'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Sección: Preferencias de la aplicación
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Preferencias',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          // Toggle simulado para notificaciones push
          SwitchListTile(
            title: const Text('Notificaciones push'),
            subtitle: const Text('Recibir alertas de nuevas tareas y reportes'),
            value: true,
            onChanged: (bool value) {
              // Acción ejecutada al cambiar el interruptor
            },
            secondary: const Icon(Icons.notifications_active_outlined),
          ),
          // Toggle funcional para forzar el Modo Oscuro
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier, // Variable global definida en main.dart
            builder: (context, ThemeMode currentMode, child) {
              return SwitchListTile(
                title: const Text('Modo oscuro forzado'),
                subtitle: const Text('Ignorar el tema del sistema'),
                value: currentMode == ThemeMode.dark,
                onChanged: (bool value) {
                  // Actualiza el estado reactivo del tema en toda la app
                  themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                },
                secondary: const Icon(Icons.dark_mode_outlined),
              );
            },
          ),
          // Selector simulado de idioma
          ListTile(
            title: const Text('Idioma'),
            subtitle: const Text('Español (Latinoamérica)'),
            leading: const Icon(Icons.language_outlined),
            onTap: () {
              // Navegar hacia el selector de idioma
            },
          ),
          const Divider(),
          
          // Sección: Gestión de Cuenta del Usuario
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Cuenta',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          // Opción para editar datos del perfil
          ListTile(
            title: const Text('Editar Perfil'),
            subtitle: const Text('Cambiar tu nombre, especialidad y teléfono'),
            leading: const Icon(Icons.person_outline),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
              );
              if (result == true && context.mounted) {
                 // Opcional: Ejecutar lógica al volver, aunque MainScreen ya refresca el estado
              }
            },
          ),
          // Opción crítica: Cerrar sesión
          ListTile(
            title: const Text('Cerrar Sesión'),
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            textColor: Colors.redAccent,
            onTap: () async {
              // Ejecuta la limpieza de sesión en la base de datos local y Riverpod
              final auth = AuthService();
              await auth.logout();
              ref.read(authStateProvider.notifier).state = null;
              
              // Redirige a la pantalla de login borrando el historial de navegación
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
