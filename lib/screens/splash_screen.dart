import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'main_screen.dart';
import '../services/auth_service.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';

/// Pantalla inicial de bienvenida (Splash Screen).
/// Muestra una animación del logotipo de EduConduct mientras comprueba 
/// de fondo si existe una sesión de usuario activa para decidir la navegación.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// Controlador maestro de las animaciones (duración y estado).
  late AnimationController _animationController;
  
  /// Animación encargada de la opacidad (Fade in) del logotipo.
  late Animation<double> _fadeAnimation;
  
  /// Animación encargada del efecto de rebote al crecer (Scale/Pop) del logotipo.
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Configura la duración total de la animación introductoria.
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Efecto de crecimiento con rebote al final.
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );
    
    // Efecto de aparición gradual.
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    // Inicia la animación y al finalizar comprueba la sesión.
    _animationController.forward().then((_) {
      _checkSession();
    });
  }

  /// Verifica en la base de datos local si hay una sesión guardada.
  /// Si la hay, navega al [MainScreen]; de lo contrario, redirige al [LoginScreen].
  void _checkSession() async {
    final auth = AuthService();
    final bool loggedIn = await auth.isLoggedIn();
    final String? email = await auth.getCurrentUserEmail();

    // Restaura el estado de autenticación en Riverpod si hay un usuario logueado.
    if (loggedIn && email != null) {
      ref.read(authStateProvider.notifier).state = email;
    }

    if (!mounted) return;

    // Pequeña pausa extra para que el usuario pueda apreciar el logo
    // antes de hacer la transición.
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                loggedIn ? const MainScreen() : const LoginScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              // Transición suave de desvanecimiento hacia la siguiente pantalla.
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/logo.png',
                width: 140,
                height: 140,
              ),
              const SizedBox(height: 24),
              Text(
                'EduConduct',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
