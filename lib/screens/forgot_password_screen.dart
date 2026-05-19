import 'package:flutter/material.dart';
import 'dart:ui';
import '../services/auth_service.dart';

/// Pantalla que gestiona el flujo de recuperación de contraseña.
/// Utiliza un proceso de dos pasos: (1) Verificar existencia del usuario, (2) Restablecer contraseña.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Controladores de texto para los campos del formulario
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  /// Indicador visual para deshabilitar botones y mostrar carga durante procesos asíncronos.
  bool _isResetting = false;
  
  /// Controla la transición de la fase 1 (verificación) a la fase 2 (cambio de contraseña).
  bool _showNewPasswordFields = false;

  /// Fase 1: Verifica si el correo ingresado pertenece a un usuario registrado.
  void _verifyEmail() async {
    if (_emailController.text.isEmpty) return;
    
    setState(() => _isResetting = true);
    
    final auth = AuthService();
    final exists = await auth.verifyUser(_emailController.text.trim());
    
    if (mounted) {
      setState(() => _isResetting = false);
      
      if (exists) {
        // Usuario encontrado, muestra los campos para nueva contraseña
        setState(() {
          _showNewPasswordFields = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario verificado. Ingresa tu nueva contraseña.')),
        );
      } else {
        // Usuario no encontrado
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('El usuario no existe'), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// Fase 2: Procesa el cambio de contraseña tras validar que los campos coinciden.
  void _resetPassword() async {
    // Validación local de coincidencia
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isResetting = true);
    
    final auth = AuthService();
    final success = await auth.resetPassword(
      _emailController.text.trim(), 
      _newPasswordController.text.trim()
    );
    
    if (mounted) {
      setState(() => _isResetting = false);
      
      if (success) {
        // Éxito: notifica al usuario y cierra la pantalla
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contraseña restablecida con éxito'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        // Fallo técnico en la base de datos local
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al restablecer la contraseña'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      // Fondo con gradiente oscuro y estilo Glassmorphism
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B0B2E), Color(0xFF6441A5)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_reset, size: 80, color: Colors.white),
                      const SizedBox(height: 20),
                      const Text(
                        'Recuperar Contraseña',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 30),
                      
                      // Interfaz condicional: Fase 1 (Verificación)
                      if (!_showNewPasswordFields) ...[
                        TextFormField(
                          controller: _emailController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Correo o Teléfono',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                            prefixIcon: const Icon(Icons.person_outline, color: Colors.white),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.cyanAccent),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isResetting ? null : _verifyEmail,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyanAccent,
                              foregroundColor: Colors.black87,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isResetting 
                                ? const CircularProgressIndicator() 
                                : const Text('VERIFICAR', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ] 
                      // Interfaz condicional: Fase 2 (Cambio de contraseña)
                      else ...[
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Nueva Contraseña',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.cyanAccent),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Confirmar Nueva Contraseña',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.cyanAccent),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isResetting ? null : _resetPassword,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orangeAccent,
                              foregroundColor: Colors.black87,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isResetting 
                                ? const CircularProgressIndicator() 
                                : const Text('CAMBIAR CONTRASEÑA', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
