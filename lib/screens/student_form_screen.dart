import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../providers/app_providers.dart';

/// Pantalla con formulario para añadir o editar los datos de un alumno
/// perteneciente a una clase específica.
class StudentFormScreen extends ConsumerStatefulWidget {
  /// Clase (materia) a la que pertenece el alumno. Utilizada para heredar colores.
  final Subject subject;
  
  /// Si es nulo, indica modo de creación. Si no, contiene los datos a editar.
  final Student? student;

  const StudentFormScreen({super.key, required this.subject, this.student});

  @override
  ConsumerState<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends ConsumerState<StudentFormScreen> {
  /// Llave para validar globalmente los campos del formulario.
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para los campos de texto
  late TextEditingController _nameController;
  late TextEditingController _healthController;
  
  /// Indicador de si el estudiante pertenece a USAER (necesidades especiales).
  bool _isUsaer = false;

  /// Sexo seleccionado por defecto.
  String _selectedGender = 'Femenino';
  
  /// Ruta local de la imagen de galería o identificador del avatar predefinido.
  String? _avatarUrl; 

  final List<String> _genders = ['Masculino', 'Femenino', 'Otro'];
  
  /// Opciones de avatares predeterminados en caso de no querer subir foto.
  final List<Map<String, dynamic>> _defaultAvatars = [
    {'name': 'dinosaur', 'icon': Icons.pets, 'color': Colors.green},
    {'name': 'lion', 'icon': Icons.cruelty_free, 'color': Colors.orange},
    {'name': 'flower', 'icon': Icons.local_florist, 'color': Colors.pink},
    {'name': 'dice', 'icon': Icons.casino, 'color': Colors.blue},
  ];

  @override
  void initState() {
    super.initState();
    // Pre-carga los datos si existe un alumno (modo edición)
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _healthController = TextEditingController(text: widget.student?.healthCondition ?? '');
    _selectedGender = widget.student?.gender ?? 'Femenino';
    _avatarUrl = widget.student?.avatarUrl;
    _isUsaer = widget.student?.isUsaer ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _healthController.dispose();
    super.dispose();
  }

  /// Abre la galería del dispositivo para seleccionar una foto de perfil real para el alumno.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _avatarUrl = 'file://${pickedFile.path}';
      });
    }
  }

  /// Valida y guarda o actualiza la información del estudiante en Riverpod.
  void _saveStudent() {
    if (_formKey.currentState!.validate()) {
      if (widget.student == null) {
        // Crear nuevo alumno
        final newStudent = Student(
          id: 'stu_${DateTime.now().millisecondsSinceEpoch}',
          name: _nameController.text.trim(),
          gender: _selectedGender,
          healthCondition: _healthController.text.trim(),
          avatarUrl: _avatarUrl ?? '',
          behaviorStatus: 'Buena', // Estatus inicial predeterminado
          missingAssignments: 0,
          isUsaer: _isUsaer,
        );
        ref.read(subjectsProvider.notifier).addStudentToSubject(widget.subject.id, newStudent);
      } else {
        // Actualizar alumno existente
        final updatedStudent = widget.student!.copyWith(
          name: _nameController.text.trim(),
          gender: _selectedGender,
          healthCondition: _healthController.text.trim(),
          avatarUrl: _avatarUrl ?? '',
          isUsaer: _isUsaer,
        );
        ref.read(subjectsProvider.notifier).updateStudentInSubject(widget.subject.id, updatedStudent);
      }
      // Retorna a la pantalla anterior con 'true' para indicar recarga
      Navigator.pop(context, true); 
    }
  }

  /// Genera un widget visual para seleccionar entre íconos predeterminados o una foto de galería.
  Widget _buildAvatarSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Avatar o Foto',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            // Renderiza la lista de íconos predefinidos
            ..._defaultAvatars.map((ava) {
              final isSelected = _avatarUrl == ava['name'];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _avatarUrl = ava['name'];
                  });
                },
                child: CircleAvatar(
                  radius: 28,
                  // Cambia el color si está seleccionado utilizando el tema de la materia
                  backgroundColor: isSelected ? widget.subject.themeColor : Colors.grey.shade200,
                  foregroundColor: isSelected ? Colors.white : ava['color'],
                  child: Icon(ava['icon'], size: 30),
                ),
              );
            }),
            // Botón para seleccionar imagen desde la galería
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 28,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: _avatarUrl != null && _avatarUrl!.startsWith('file://')
                    ? FileImage(File(_avatarUrl!.replaceFirst('file://', '')))
                    : null,
                // Muestra ícono de cámara solo si NO hay una foto seleccionada
                child: _avatarUrl != null && _avatarUrl!.startsWith('file://')
                    ? null
                    : const Icon(Icons.photo_camera, size: 24, color: Colors.black54),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Alumno' : 'Añadir Alumno'),
        // El color del AppBar coincide con el de la clase para coherencia visual
        backgroundColor: widget.subject.themeColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAvatarSelector(),
              const SizedBox(height: 32),
              
              // Campo: Nombre del Alumno
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre Completo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              // Selector: Sexo
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Sexo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.wc),
                ),
                items: _genders.map((gender) {
                  return DropdownMenuItem(
                    value: gender,
                    child: Text(gender),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    if (value != null) _selectedGender = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              const SizedBox(height: 24),
              
              // Campo: Condición de Salud
              TextFormField(
                controller: _healthController,
                decoration: const InputDecoration(
                  labelText: 'Condición de salud / física (Opcional)',
                  hintText: 'Ej. Hiperactividad, asma, etc.',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.health_and_safety),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              
              // Toggle: Indicador USAER
              SwitchListTile(
                title: const Text('Alumno de USAER', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Servicio de apoyo a la educación regular'),
                value: _isUsaer,
                activeColor: Colors.orange,
                onChanged: (bool value) {
                  setState(() {
                    _isUsaer = value;
                  });
                },
                secondary: Icon(
                  Icons.power_settings_new,
                  color: _isUsaer ? Colors.orange : Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              
              // Botón Principal de Acción
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _saveStudent,
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.subject.themeColor,
                  ),
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Guardar Alumno',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
