import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subject.dart';
import '../providers/app_providers.dart';
import 'dart:math';

/// Pantalla que presenta un formulario para crear una nueva clase/materia 
/// o editar una ya existente.
class ClassFormScreen extends ConsumerStatefulWidget {
  /// Si [subject] es nulo, la pantalla asume el modo "Creación".
  /// Si se proporciona un objeto [subject], asume el modo "Edición".
  final Subject? subject; 

  const ClassFormScreen({super.key, this.subject});

  @override
  ConsumerState<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends ConsumerState<ClassFormScreen> {
  /// Llave global para identificar y validar el formulario de manera unificada.
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de texto para capturar los datos ingresados por el usuario.
  late TextEditingController _nameController;
  late TextEditingController _sectionController;
  late TextEditingController _roomController;
  
  /// Almacena el color seleccionado por el usuario para identificar la materia.
  late Color _selectedColor;

  /// Paleta de colores predefinida de la cual el profesor puede elegir.
  final List<Color> _colorOptions = [
    Colors.blue.shade700,
    Colors.red.shade700,
    Colors.green.shade800,
    Colors.orange.shade800,
    Colors.deepPurple.shade700,
    Colors.teal.shade700,
    Colors.pink.shade700,
    Colors.indigo.shade700,
    Colors.amber.shade800,
    Colors.cyan.shade800,
  ];

  @override
  void initState() {
    super.initState();
    // Inicializa los controladores con los datos de la materia si es modo edición,
    // o con cadenas vacías si es creación.
    _nameController = TextEditingController(text: widget.subject?.name ?? '');
    _sectionController = TextEditingController(text: widget.subject?.section ?? '');
    _roomController = TextEditingController(text: widget.subject?.room ?? '');
    
    // Por defecto selecciona el primer color, a menos que se edite uno existente.
    _selectedColor = widget.subject?.themeColor ?? _colorOptions[0];
  }

  @override
  void dispose() {
    // Libera los recursos de los controladores cuando la pantalla se destruye.
    _nameController.dispose();
    _sectionController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  /// Valida el formulario y despacha la acción (Crear o Actualizar) hacia el Provider.
  void _saveClass() {
    if (_formKey.currentState!.validate()) {
      if (widget.subject == null) {
        // Crear nueva clase
        final newSubject = Subject(
          // Genera un ID rudimentario basado en la fecha y hora actuales.
          id: 's_${DateTime.now().millisecondsSinceEpoch}',
          name: _nameController.text.trim(),
          section: _sectionController.text.trim(),
          room: _roomController.text.trim(),
          themeColor: _selectedColor,
          students: [], // Lista vacía por defecto
        );
        // Llama al Notifier de Riverpod para añadir la clase globalmente.
        ref.read(subjectsProvider.notifier).addSubject(newSubject);
      } else {
        // Actualizar clase existente usando el método copyWith.
        final updatedSubject = widget.subject!.copyWith(
          name: _nameController.text.trim(),
          section: _sectionController.text.trim(),
          room: _roomController.text.trim(),
          themeColor: _selectedColor,
        );
        // Llama al Notifier para actualizar los datos.
        ref.read(subjectsProvider.notifier).updateSubject(updatedSubject);
      }
      
      // Retorna 'true' a la pantalla anterior para indicar que hubo cambios (forzar refresco).
      Navigator.pop(context, true); 
    }
  }

  /// Componente visual (Grid) que renderiza círculos seleccionables para elegir el color.
  Widget _buildColorPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Color de la Clase',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _colorOptions.map((color) {
            final isSelected = _selectedColor.value == color.value;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColor = color;
                });
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  // Si el color está seleccionado, dibuja un borde blanco/negro resaltado.
                  border: isSelected
                      ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determina el modo revisando si el objeto subject es nulo.
    final isEditing = widget.subject != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Clase' : 'Crear Clase'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Campo: Nombre de la Clase
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la clase',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.class_),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Campo: Grupo / Sección
              TextFormField(
                controller: _sectionController,
                decoration: const InputDecoration(
                  labelText: 'Grupo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.group),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa un grupo';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Campo: Salón / Aula
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(
                  labelText: 'Salón',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.room),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa un salón';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              // Componente selector de color
              _buildColorPicker(),
              const SizedBox(height: 48),
              // Botón de Guardar
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _saveClass,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Guardar Clase',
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
