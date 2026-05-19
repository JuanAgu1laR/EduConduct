import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dashboard_screen.dart';
import 'class_form_screen.dart';
import 'class_detail_screen.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import 'settings_screen.dart';
import 'reports_screen.dart';
import 'notifications_screen.dart';
import 'profile_setup_screen.dart';
import 'login_screen.dart';
import 'dart:io';

/// La pantalla principal de la aplicación que sirve como contenedor maestro (Scaffold).
/// Maneja la navegación inferior (BottomNavigationBar), el menú lateral (Drawer),
/// y mantiene el estado global visual como el usuario activo.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> with SingleTickerProviderStateMixin {
  /// Índice actual de la barra de navegación inferior (0: Mis Clases, 1: Reportes).
  int _selectedIndex = 0;
  
  /// Caché local de la información del usuario actual (nombre, avatar).
  Map<String, dynamic>? _userData;
  
  /// Controlador para las pestañas dentro de la vista de Reportes.
  late TabController _tabController;

  /// Retorna las pantallas disponibles para la navegación principal.
  List<Widget> _screens(TabController controller) => [
    const DashboardScreen(),
    ReportsScreen(tabController: controller),
  ];

  @override
  void initState() {
    super.initState();
    // Inicializa el controlador con 2 pestañas para la pantalla de Reportes
    _tabController = TabController(length: 2, vsync: this);
    _loadUserData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Carga la información del usuario en sesión usando el [AuthService]
  /// para poblar el menú lateral (Drawer).
  void _loadUserData() async {
    final auth = AuthService();
    final data = await auth.getCurrentUserData();
    setState(() {
      _userData = data;
    });
  }

  /// Cambia la pestaña activa en la barra de navegación inferior.
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  /// Lanza la aplicación de calendario nativa del sistema operativo (Android/iOS).
  Future<void> _openCalendar() async {
    Uri? uri;
    if (Platform.isAndroid) {
      uri = Uri.parse('content://calendar/time/');
    } else if (Platform.isIOS) {
      uri = Uri.parse('calshow:');
    }

    if (uri != null) {
      try {
        if (Platform.isAndroid) {
          // Intenta una secuencia de URIs conocidos para diferentes versiones de Android
          final uris = [
            Uri.parse('content://com.android.calendar/time/'),
            Uri.parse('google.calendar:'),
            Uri.parse('intent:#Intent;action=android.intent.action.MAIN;category=android.intent.category.APP_CALENDAR;end'),
            Uri.parse('https://calendar.google.com/'),
          ];

          for (final u in uris) {
            try {
              if (await launchUrl(u, mode: LaunchMode.externalApplication)) {
                return;
              }
            } catch (_) {
              continue;
            }
          }
        } else {
          // Lógica para iOS
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          } else {
            throw 'Could not launch $uri';
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo abrir el calendario nativo')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Mis Clases' : 'Registro de Reportes'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          // Botón de configuración
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
              _loadUserData(); // Refresca el menú lateral al volver
            },
          ),
          // Menú desplegable de opciones extras (Ayuda)
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'Ayuda') {
                final Uri url = Uri.parse('https://imaginative-dolphin-46457c.netlify.app');
                if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No se pudo abrir el enlace de ayuda')),
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'Ayuda',
                child: Text('Ayuda'),
              ),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
        // Si estamos en la pestaña de Reportes, muestra el TabBar interno
        bottom: _selectedIndex == 1
            ? TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Reportes de Clase'),
                  Tab(text: 'Reportes de Alumnos'),
                ],
              )
            : null,
      ),
      // Cuerpo dinámico según la selección de la barra inferior
      body: _screens(_tabController)[_selectedIndex],
      
      // Botón flotante central para añadir una nueva clase
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ClassFormScreen(),
            ),
          );
          if (result == true) {
            // Fuerza la recarga del dashboard si se creó una clase
            setState(() {});
          }
        },
        backgroundColor: const Color(0xFF7B51DB), // Color morado institucional
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      // Barra de navegación inferior personalizada
      bottomNavigationBar: BottomAppBar(
        padding: EdgeInsets.zero,
        height: 70,
        elevation: 8,
        shape: const CircularNotchedRectangle(),
        notchMargin: 6.0,
        shadowColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildNavItem(0, Icons.school, 'Aula'),
            const SizedBox(width: 80), // Espacio central para el botón flotante
            _buildNavItem(1, Icons.bar_chart, 'Reportes'),
          ],
        ),
      ),
      
      // Menú lateral (Drawer)
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabecera del Drawer
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Text(
                  'EduConduct',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
              // Enlaces principales del menú
              ListTile(
                leading: const Icon(Icons.class_outlined),
                title: const Text('Clases', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 0);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Calendario', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  _openCalendar();
                },
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notificaciones', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                  );
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Divider(),
              ),
              // Subtítulo de Clases
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Text(
                  'Mis Clases',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              // Lista dinámica de materias desde Riverpod
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final subjects = ref.watch(subjectsProvider);
                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: subjects.length,
                      itemBuilder: (context, index) {
                        final subject = subjects[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24.0),
                          leading: Icon(
                            Icons.folder_outlined,
                            color: subject.themeColor,
                          ),
                          title: Text(
                            subject.name,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          onTap: () {
                            Navigator.pop(context);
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
                  },
                ),
              ),
              const Divider(height: 1),
              // Perfil de Usuario y Cerrar Sesión en la parte inferior
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: InkWell(
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
                    );
                    _loadUserData(); // Actualiza tras editar perfil
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                          backgroundImage: _userData?['avatarUrl'] != null && _userData!['avatarUrl'].startsWith('file://')
                              ? FileImage(File(_userData!['avatarUrl'].replaceFirst('file://', '')))
                              : null,
                          child: _userData?['avatarUrl'] == null
                              ? Text(
                                  (_userData?['name'] ?? 'P').substring(0, 1).toUpperCase(),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userData?['name'] ?? 'Profesor',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                ref.watch(authStateProvider) ?? 'Usuario EduConduct',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'logout') {
                              final auth = AuthService();
                              await auth.logout();
                              ref.read(authStateProvider.notifier).state = null;
                              if (context.mounted) {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                                  (route) => false,
                                );
                              }
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'logout',
                              child: Row(
                                children: [
                                  Icon(Icons.logout, color: Colors.red, size: 20),
                                  SizedBox(width: 8),
                                  Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                          icon: const Icon(Icons.more_horiz),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construye un botón individual para la barra de navegación inferior.
  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? const Color(0xFF7B51DB) : Colors.grey;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
