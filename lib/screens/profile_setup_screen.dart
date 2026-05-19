import 'package:flutter/material.dart';
import '../services/auth_service.dart';

import 'dart:io';
import 'package:image_picker/image_picker.dart';

/// Pantalla para la configuración y edición del perfil del usuario (profesor).
/// Permite modificar datos personales y elegir una foto de perfil (avatar) desde la galería.
class ProfileSetupScreen extends StatefulWidget {
  /// Si es true, la pantalla se muestra durante el primer inicio de sesión ("Configurar Perfil").
  /// Si es false, se muestra como "Editar Perfil" desde el menú de ajustes.
  final bool isInitial;
  const ProfileSetupScreen({super.key, this.isInitial = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  // Controladores de texto para los campos del perfil
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _yearsController = TextEditingController();
  
  /// Ruta local de la imagen de perfil seleccionada. Si es nulo, se usa un ícono genérico.
  String? _imagePath;
  
  /// Indicador de carga visual para deshabilitar interacciones mientras se guardan los datos.
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Al abrir la pantalla, se precargan los datos almacenados del usuario.
    _loadCurrentData();
  }

  /// Recupera los metadatos del usuario logueado actualmente usando [AuthService].
  void _loadCurrentData() async {
    final auth = AuthService();
    final data = await auth.getCurrentUserData();
    if (data != null) {
      setState(() {
        _nameController.text = data['name'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _specialtyController.text = data['specialty'] ?? '';
        _yearsController.text = data['yearsExperience']?.toString() ?? '0';
        _imagePath = data['avatarUrl'];
      });
    }
  }

  /// Utiliza la librería [image_picker] para abrir la galería del dispositivo
  /// y seleccionar una foto. Retorna una ruta de archivo local.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // Solo permite elegir imágenes de la galería (no cámara en este flujo).
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        // Se le adjunta el prefijo 'file://' para manejo uniforme a través de la app.
        _imagePath = 'file://${image.path}';
      });
    }
  }

  /// Guarda los cambios en la base de datos local y cierra la pantalla.
  void _save() async {
    setState(() => _isLoading = true);
    final auth = AuthService();
    
    await auth.updateCurrentUserData({
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'specialty': _specialtyController.text.trim(),
      'yearsExperience': int.tryParse(_yearsController.text.trim()) ?? 0,
      'avatarUrl': _imagePath,
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado con éxito'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true); // Retorna true para refrescar la UI subyacente.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isInitial ? 'Configurar Perfil' : 'Editar Perfil'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Widget del Avatar
            GestureDetector(
              onTap: _pickImage, // Abre la galería al tocar
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.deepPurple.shade100,
                    // Si existe un path válido, muestra la imagen seleccionada
                    backgroundImage: _imagePath != null && _imagePath!.startsWith('file://')
                        ? FileImage(File(_imagePath!.replaceFirst('file://', '')))
                        : null,
                    // Si no, muestra el icono de usuario genérico
                    child: _imagePath == null || !_imagePath!.startsWith('file://')
                        ? const Icon(Icons.person, size: 80, color: Colors.deepPurple)
                        : null,
                  ),
                  // Insignia de cámara superpuesta
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.deepPurple,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            // Campos de Formulario
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre Completo',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _specialtyController,
              decoration: const InputDecoration(
                labelText: 'Especialidad',
                prefixIcon: Icon(Icons.book_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _yearsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Años de Experiencia',
                prefixIcon: Icon(Icons.timeline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 40),
            
            // Botón de Guardar
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('GUARDAR CAMBIOS', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
