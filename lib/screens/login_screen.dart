import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'main_screen.dart'; 
import '../services/auth_service.dart';
import 'forgot_password_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';

/// Pantalla que maneja tanto el Inicio de Sesión como el Registro de nuevos usuarios.
/// Utiliza animaciones complejas y diseño Glassmorphism para una experiencia moderna.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  /// Llave global para validar el estado del formulario (inputs).
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de texto para los campos de inicio de sesión
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController(); // Usado solo en registro
  
  // Controladores adicionales requeridos específicamente para crear cuenta
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _yearsController = TextEditingController();

  /// Controla la visibilidad del texto de la contraseña.
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  
  /// Indica si la app está procesando una solicitud de red/base de datos.
  bool _isLoading = false;
  
  /// Determina si la pantalla está en modo "Inicio de sesión" (true) o "Registro" (false).
  bool _isLogin = true;

  /// Controlador para la animación continua del fondo de la pantalla.
  late AnimationController _bgAnimationController;

  @override
  void initState() {
    super.initState();
    // Configura un loop infinito de 10 segundos para animar el fondo.
    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _specialtyController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  /// Procesa el envío del formulario validando los campos y usando [AuthService].
  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final auth = AuthService();
      try {
        final email = _emailController.text.trim();
        if (_isLogin) {
          // Lógica de inicio de sesión
          final success = await auth.login(
            email,
            _passwordController.text.trim(),
          );
          
          if (success) {
            // Actualiza el estado global de Riverpod con el usuario activo.
            ref.read(authStateProvider.notifier).state = email;
            if (mounted) {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const MainScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Correo o contraseña incorrectos'), backgroundColor: Colors.red),
              );
            }
          }
        } else {
          // Lógica de registro de nuevo usuario
          final extraData = {
            'name': _nameController.text.trim(),
            'phone': _phoneController.text.trim(),
            'specialty': _specialtyController.text.trim(),
            'yearsExperience': int.tryParse(_yearsController.text.trim()) ?? 0,
            'email': email,
          };

          final success = await auth.register(
            email,
            _passwordController.text.trim(),
            extraData,
          );

          if (success) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Registro exitoso. ¡Inicia sesión!'),
                  backgroundColor: Colors.green,
                ),
              );
              _toggleMode(); // Cambia de nuevo a la vista de login tras el éxito
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('El usuario ya existe'), backgroundColor: Colors.red),
              );
            }
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  /// Alterna entre el modo 'Inicio de sesión' y 'Registro', reseteando formularios.
  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
      _nameController.clear();
      _phoneController.clear();
      _specialtyController.clear();
      _yearsController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Colores para el fondo degradado en modo Login (diferentes tonos de morado)
    final loginColors = [
      const Color(0xFF1B0B2E), // Violeta oscuro
      const Color(0xFF2A0845), // Morado oscuro
      const Color(0xFF6441A5), // Morado medio
    ];

    // Colores para el fondo degradado en modo Registro
    final registerColors = [
      const Color(0xFF2C1B4D), // Morado oscuro/azulado
      const Color(0xFF4A00E0), // Morado vibrante
      const Color(0xFF8E2DE2), // Morado brillante
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
          // Fondo animado que cambia dependiendo del estado (login/registro)
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isLogin ? loginColors : registerColors,
              ),
            ),
          ),
          
          // Elementos flotantes decorativos (Burbujas en el fondo)
          AnimatedPositioned(
            duration: const Duration(seconds: 1),
            top: _isLogin ? -size.width * 0.2 : -size.width * 0.1,
            left: _isLogin ? -size.width * 0.1 : -size.width * 0.2, 
            right: _isLogin ? -size.width * 0.1 : -size.width * 0.2,
            child: Container(
              width: _isLogin ? size.width * 0.6 : size.width * 0.7,
              height: _isLogin ? size.width * 0.6 : size.width * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _isLogin 
                      ? const Color(0xFF9D50BB).withOpacity(0.5) 
                      : const Color(0xFFD500F9).withOpacity(0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(seconds: 1),
            bottom: _isLogin ? -size.width * 0.3 : -size.width * 0.2,
            right: _isLogin ? -size.width * 0.2 : -size.width * 0.1,
            left: _isLogin ? -size.width * 0.2 : -size.width * 0.2,
            child: Container(
              width: _isLogin ? size.width * 0.8 : size.width * 0.6,
              height: _isLogin ? size.width * 0.8 : size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _isLogin 
                      ? Colors.cyanAccent.withOpacity(0.3) 
                      : Colors.orangeAccent.withOpacity(0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Contenido principal desplazable
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                switchInCurve: Curves.easeIn,
                switchOutCurve: Curves.easeOut,
                child: Column(
                  key: ValueKey<bool>(_isLogin),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Título / Logo dinámico
                    Icon(
                      _isLogin ? Icons.school_rounded : Icons.person_add_alt_1_outlined,
                      size: _isLogin ? 100 : 90,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isLogin ? '¡Hola de nuevo!' : 'Crear Cuenta',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin ? 'Tu aula, en tus manos' : 'Empieza a organizar tu vida',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Tarjeta Translúcida (Glassmorphism)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // Campos extras mostrados sólo durante el Registro
                                if (!_isLogin) ...[
                                  TextFormField(
                                    controller: _nameController,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Nombre Completo',
                                      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                      prefixIcon: const Icon(Icons.person_outline, color: Colors.white),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(color: Colors.orangeAccent),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    validator: (value) => value!.isEmpty ? 'Ingresa tu nombre' : null,
                                  ),
                                  const SizedBox(height: 20),
                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Teléfono',
                                      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                      prefixIcon: const Icon(Icons.phone_outlined, color: Colors.white),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(color: Colors.orangeAccent),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    validator: (value) => value!.isEmpty ? 'Ingresa tu teléfono' : null,
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          controller: _specialtyController,
                                          style: const TextStyle(color: Colors.white),
                                          decoration: InputDecoration(
                                            labelText: 'Especialidad',
                                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                            prefixIcon: const Icon(Icons.book_outlined, color: Colors.white),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(color: Colors.orangeAccent),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        flex: 1,
                                        child: TextFormField(
                                          controller: _yearsController,
                                          keyboardType: TextInputType.number,
                                          style: const TextStyle(color: Colors.white),
                                          decoration: InputDecoration(
                                            labelText: 'Años exp.',
                                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(color: Colors.orangeAccent),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                ],

                                // Campo del Correo (Usado en Login y Registro)
                                TextFormField(
                                  controller: _emailController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    labelText: 'Correo Electrónico',
                                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                    prefixIcon: const Icon(Icons.email_outlined, color: Colors.white),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: _isLogin ? Colors.cyanAccent : Colors.orangeAccent),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    errorStyle: const TextStyle(color: Colors.redAccent),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor ingresa tu correo';
                                    }
                                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                    if (!emailRegex.hasMatch(value)) {
                                      return 'Ingresa un correo válido';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Campo de Contraseña
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: !_isPasswordVisible,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    labelText: 'Contraseña',
                                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                    prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: _isLogin ? Colors.cyanAccent : Colors.orangeAccent),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    errorStyle: const TextStyle(color: Colors.redAccent),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor ingresa tu contraseña';
                                    }
                                    if (value.length < 6) {
                                      return 'La contraseña debe tener mínimo 6 caracteres';
                                    }
                                    return null;
                                  },
                                ),

                                // Opción recuperar contraseña sólo en modo Login
                                if (_isLogin)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                                        );
                                      },
                                      child: const Text(
                                        '¿Olvidaste tu contraseña?',
                                        style: TextStyle(color: Colors.cyanAccent),
                                      ),
                                    ),
                                  ),

                                // Confirmación de Contraseña (Sólo en registro)
                                if (!_isLogin) ...[
                                  const SizedBox(height: 20),
                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    obscureText: !_isConfirmPasswordVisible,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Confirmar Contraseña',
                                      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                          color: Colors.white.withOpacity(0.7),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                          });
                                        },
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(color: Colors.orangeAccent),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      errorStyle: const TextStyle(color: Colors.redAccent),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Por favor confirma tu contraseña';
                                      }
                                      if (value != _passwordController.text) {
                                        return 'Las contraseñas no coinciden';
                                      }
                                      return null;
                                    },
                                  ),
                                ],

                                const SizedBox(height: 30),

                                // Botón Principal de Acción (Login o Registro)
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _isLogin ? Colors.cyanAccent : Colors.orangeAccent,
                                      foregroundColor: Colors.black87,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 5,
                                    ),
                                    child: _isLoading
                                        ? const CircularProgressIndicator(color: Colors.black87)
                                        : Text(
                                            _isLogin ? 'INICIAR SESIÓN' : 'REGISTRARSE',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Botón para alternar modo (Login <-> Registro)
                    TextButton(
                      onPressed: _toggleMode,
                      child: RichText(
                        text: TextSpan(
                          text: _isLogin ? "¿No tienes una cuenta? " : "¿Ya tienes cuenta? ",
                          style: TextStyle(color: Colors.white.withOpacity(0.7)),
                          children: [
                            TextSpan(
                              text: _isLogin ? "Regístrate" : "Inicia Sesión",
                              style: TextStyle(
                                color: _isLogin ? Colors.cyanAccent : Colors.orangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}
