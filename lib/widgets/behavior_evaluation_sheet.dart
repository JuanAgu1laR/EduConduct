import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';
import '../models/behavior_event.dart';
import '../services/notification_service.dart';

/// Un bottom sheet interactivo para registrar eventos de comportamiento 
/// (positivos o a mejorar) de un estudiante específico en tiempo real.
class BehaviorEvaluationSheet extends StatefulWidget {
  /// El estudiante que está siendo evaluado en esta sesión.
  final Student student;
  
  /// Callback disparado cuando se añade con éxito un nuevo evento de comportamiento.
  final Function(BehaviorEvent) onEventAdded;
  
  /// Callback opcional para navegar al siguiente estudiante de la lista, si existe.
  final VoidCallback? onNextPressed;
  
  /// Indica si existe un estudiante posterior en la lista para habilitar el botón 'Siguiente'.
  final bool hasNext;

  /// Constructor principal de la hoja de evaluación.
  const BehaviorEvaluationSheet({
    super.key,
    required this.student,
    required this.onEventAdded,
    this.onNextPressed,
    this.hasNext = false,
  });

  @override
  State<BehaviorEvaluationSheet> createState() => _BehaviorEvaluationSheetState();
}

class _BehaviorEvaluationSheetState extends State<BehaviorEvaluationSheet> {
  /// Acumulador temporal de los puntos generados durante esta apertura específica de la hoja.
  int _sessionPoints = 0;
  
  /// Contador de observaciones negativas consecutivas registradas en esta sesión.
  int _negativeObservations = 0;
  
  /// Lista predeterminada de habilidades o comportamientos positivos a reconocer.
  final List<Map<String, dynamic>> _positiveBehaviors = [
    {'title': 'Ayudando a otros', 'icon': Icons.favorite, 'points': 1, 'dimension': 'Empatía', 'color': Colors.pink},
    {'title': 'En la tarea', 'icon': Icons.menu_book, 'points': 1, 'dimension': 'Autocontrol', 'color': Colors.blue},
    {'title': 'Participando', 'icon': Icons.front_hand, 'points': 1, 'dimension': 'Participación', 'color': Colors.orange},
    {'title': 'Persistencia', 'icon': Icons.trending_up, 'points': 1, 'dimension': 'Resiliencia', 'color': Colors.purple},
    {'title': 'Trabajo en equipo', 'icon': Icons.groups, 'points': 1, 'dimension': 'Colaboración', 'color': Colors.green},
    {'title': 'Trabajando duro', 'icon': Icons.construction, 'points': 1, 'dimension': 'Esfuerzo', 'color': Colors.teal},
  ];

  /// Lista predeterminada de habilidades o áreas de oportunidad que necesitan trabajo.
  final List<Map<String, dynamic>> _needsWorkBehaviors = [
    {'title': 'Interrumpiendo', 'icon': Icons.record_voice_over, 'points': -1, 'dimension': 'Autocontrol', 'color': Colors.red},
    {'title': 'Fuera de tarea', 'icon': Icons.directions_run, 'points': -1, 'dimension': 'Enfoque', 'color': Colors.deepOrange},
    {'title': 'Falta de respeto', 'icon': Icons.do_not_disturb_alt, 'points': -1, 'dimension': 'Empatía', 'color': Colors.brown},
    {'title': 'No preparado', 'icon': Icons.backpack, 'points': -1, 'dimension': 'Responsabilidad', 'color': Colors.grey},
  ];

  /// Dimensiones estándar disponibles al crear nuevas habilidades personalizadas.
  final List<String> _categories = [
    'Autocontrol', 'Participación', 'Empatía', 'Esfuerzo', 'Responsabilidad', 'Colaboración', 'Otro'
  ];

  /// Lista de iconos que los profesores pueden elegir para sus habilidades personalizadas.
  final List<IconData> _availableIcons = [
    Icons.favorite, Icons.menu_book, Icons.front_hand, Icons.trending_up,
    Icons.groups, Icons.construction, Icons.star, Icons.rocket_launch,
    Icons.record_voice_over, Icons.directions_run, Icons.do_not_disturb_alt,
    Icons.backpack, Icons.warning, Icons.error_outline, Icons.bolt, Icons.psychology
  ];

  @override
  void initState() {
    super.initState();
    // Cargar cualquier habilidad que el maestro haya creado anteriormente.
    _loadCustomSkills();
  }

  /// Recupera desde [SharedPreferences] las habilidades personalizadas (custom) 
  /// y las inserta en sus listas correspondientes (positivas o negativas).
  void _loadCustomSkills() async {
    final prefs = await SharedPreferences.getInstance();
    final String? skillsJson = prefs.getString('custom_skills');
    if (skillsJson != null) {
      final List<dynamic> decoded = jsonDecode(skillsJson);
      setState(() {
        for (var skill in decoded) {
          final mapped = {
            'id': skill['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
            'title': skill['title'],
            'points': skill['points'],
            'dimension': skill['dimension'],
            'icon': IconData(skill['iconCode'] ?? (skill['points'] >= 0 ? Icons.lightbulb.codePoint : Icons.warning.codePoint), fontFamily: 'MaterialIcons'),
            'color': skill['points'] >= 0 ? Colors.amber : Colors.blueGrey,
            'isCustom': true,
          };
          if (skill['points'] >= 0) {
            _positiveBehaviors.add(mapped);
          } else {
            _needsWorkBehaviors.add(mapped);
          }
        }
      });
    }
  }

  /// Guarda en [SharedPreferences] todas las habilidades marcadas como 'isCustom' 
  /// para que estén disponibles en futuras evaluaciones.
  void _saveAllCustomSkills() async {
    final prefs = await SharedPreferences.getInstance();
    final customPositive = _positiveBehaviors.where((b) => b['isCustom'] == true);
    final customNegative = _needsWorkBehaviors.where((b) => b['isCustom'] == true);
    
    final allCustom = [...customPositive, ...customNegative].map((s) => {
      'id': s['id'],
      'title': s['title'],
      'points': s['points'],
      'dimension': s['dimension'],
      'iconCode': (s['icon'] as IconData).codePoint,
    }).toList();
    
    await prefs.setString('custom_skills', jsonEncode(allCustom));
  }

  /// Despliega un diálogo que permite al profesor crear una nueva habilidad 
  /// o editar una ya existente especificando título, categoría, ícono y puntos.
  void _addNewSkill(bool isPositive, {Map<String, dynamic>? existingSkill}) async {
    final nameController = TextEditingController(text: existingSkill?['title'] ?? '');
    String selectedCategory = existingSkill?['dimension'] ?? _categories.first;
    int points = existingSkill?['points'] ?? (isPositive ? 1 : -1);
    IconData selectedIcon = existingSkill?['icon'] ?? (isPositive ? Icons.star : Icons.warning);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existingSkill != null ? 'Editar Habilidad' : (isPositive ? 'Nueva Habilidad Positiva' : 'Nueva Habilidad a Mejorar')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre de la habilidad'),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => setDialogState(() => selectedCategory = val!),
                ),
                const SizedBox(height: 16),
                const Text('Elegir Ícono', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  width: 300,
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8),
                    itemCount: _availableIcons.length,
                    itemBuilder: (context, index) {
                      final icon = _availableIcons[index];
                      final isSel = selectedIcon == icon;
                      return IconButton(
                        icon: Icon(icon, color: isSel ? Theme.of(context).primaryColor : Colors.grey),
                        onPressed: () => setDialogState(() => selectedIcon = icon),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('Puntos: $points', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => setDialogState(() => points = isPositive ? (points > 1 ? points - 1 : 1) : (points < -1 ? points + 1 : -1)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => setDialogState(() => points = isPositive ? points + 1 : points - 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Navigator.pop(context, {
                    'id': existingSkill?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
                    'title': nameController.text,
                    'points': points,
                    'icon': selectedIcon,
                    'dimension': selectedCategory,
                    'color': isPositive ? Colors.amber : Colors.blueGrey,
                    'isCustom': true,
                  });
                }
              },
              child: Text(existingSkill != null ? 'Guardar' : 'Añadir'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (existingSkill != null) {
          // Actualizar habilidad existente
          if (isPositive) {
            final idx = _positiveBehaviors.indexWhere((b) => b['id'] == existingSkill['id']);
            if (idx != -1) _positiveBehaviors[idx] = result;
          } else {
            final idx = _needsWorkBehaviors.indexWhere((b) => b['id'] == existingSkill['id']);
            if (idx != -1) _needsWorkBehaviors[idx] = result;
          }
        } else {
          // Agregar nueva habilidad
          if (isPositive) {
            _positiveBehaviors.add(result);
          } else {
            _needsWorkBehaviors.add(result);
          }
        }
      });
      _saveAllCustomSkills();
    }
  }

  /// Despliega un diálogo de confirmación y elimina una habilidad personalizada.
  void _deleteSkill(bool isPositive, Map<String, dynamic> skill) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar habilidad?'),
        content: Text('¿Estás seguro de que deseas eliminar "${skill['title']}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        if (isPositive) {
          _positiveBehaviors.removeWhere((b) => b['id'] == skill['id']);
        } else {
          _needsWorkBehaviors.removeWhere((b) => b['id'] == skill['id']);
        }
      });
      _saveAllCustomSkills();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.95,
        padding: const EdgeInsets.only(top: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Cabecera con foto del estudiante y puntos de la sesión
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  _buildAvatar(widget.student),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Evaluar a ${widget.student.name}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Puntos totales: ${widget.student.totalPoints + _sessionPoints} (${_sessionPoints > 0 ? '+' : ''}$_sessionPoints en esta sesión)',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Pestañas de Positivo / Necesita Trabajo
            TabBar(
              tabs: const [
                Tab(text: 'Positivo', icon: Icon(Icons.thumb_up_outlined)),
                Tab(text: 'Necesita Trabajo', icon: Icon(Icons.build_circle_outlined)),
              ],
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              indicatorColor: Theme.of(context).colorScheme.primary,
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildBehaviorsGrid(true),
                  _buildBehaviorsGrid(false),
                ],
              ),
            ),
            // Barra de acción inferior (Terminar y/o Siguiente)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check),
                      label: const Text('Terminar'),
                    ),
                    if (widget.hasNext && widget.onNextPressed != null)
                      FilledButton.icon(
                        onPressed: widget.onNextPressed,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Siguiente'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Determina y renderiza visualmente el avatar del estudiante, ya sea de 
  /// la galería, un archivo local, o avatares por defecto.
  Widget _buildAvatar(Student student) {
    if (student.avatarUrl.isEmpty) {
      return CircleAvatar(
        radius: 24,
        backgroundColor: Colors.blue.shade100,
        child: Text(student.name[0].toUpperCase()),
      );
    } else if (student.avatarUrl.startsWith('file://')) {
       return CircleAvatar(
         radius: 24, 
         backgroundImage: FileImage(File(student.avatarUrl.replaceFirst('file://', ''))),
       );
    } else {
       IconData iconData = Icons.person;
       if (student.avatarUrl == 'dinosaur') iconData = Icons.pets;
       else if (student.avatarUrl == 'lion') iconData = Icons.cruelty_free;
       else if (student.avatarUrl == 'flower') iconData = Icons.local_florist;
       else if (student.avatarUrl == 'dice') iconData = Icons.casino;
       return CircleAvatar(radius: 24, backgroundColor: Colors.blue.shade100, child: Icon(iconData));
    }
  }

  /// Construye la grilla de botones correspondientes a las habilidades.
  Widget _buildBehaviorsGrid(bool isPositive) {
    final behaviors = isPositive ? _positiveBehaviors : _needsWorkBehaviors;
    
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: behaviors.length + 1, // +1 reservado para el botón 'Añadir'
      itemBuilder: (context, index) {
        if (index == behaviors.length) {
          return _AddSkillButton(onTap: () => _addNewSkill(isPositive), isPositive: isPositive);
        }
        
        final item = behaviors[index];
        final bool isCustom = item['isCustom'] == true;

        return _BehaviorButton(
          title: item['title'] as String,
          icon: item['icon'] as IconData,
          points: item['points'] as int,
          color: item['color'] as Color,
          isPositive: isPositive,
          isCustom: isCustom,
          onEdit: () => _addNewSkill(isPositive, existingSkill: item),
          onDelete: () => _deleteSkill(isPositive, item),
          onTap: () async {
            // Crea el evento del historial conductual.
            final event = BehaviorEvent(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              studentId: widget.student.id,
              type: isPositive ? 'positive' : 'needs_work',
              dimension: item['dimension'] as String,
              description: item['title'] as String,
              points: item['points'] as int,
              timestamp: DateTime.now(),
            );
            
            setState(() {
              _sessionPoints += event.points;
              if (!isPositive) {
                _negativeObservations++;
              }
            });
            
            // Envía el evento al padre (usualmente Provider)
            widget.onEventAdded(event);
            
            // Si el alumno acumula 3 observaciones negativas seguidas, envía notificación local.
            if (_negativeObservations == 3) {
              NotificationService.showNeedsImprovementAlert(
                widget.student.name, 
                item['dimension'] as String, 
                _negativeObservations
              );
            }
            
            // Retroalimentación visual inmediata
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Puntos sumados a ${widget.student.name}'),
                duration: const Duration(seconds: 1),
                backgroundColor: item['color'] as Color,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        );
      },
    );
  }
}

/// Botón visual específico al final de la cuadrícula, diseñado para añadir nuevas habilidades.
class _AddSkillButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isPositive;

  const _AddSkillButton({required this.onTap, required this.isPositive});

  @override
  Widget build(BuildContext context) {
    final color = isPositive ? Colors.green : Colors.red;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2), style: BorderStyle.solid, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle, color: color, size: 36),
            const SizedBox(height: 8),
            Text(
              'Crear\nHabilidad',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Representa el bloque de interfaz de usuario (el botón interactivo) 
/// de cada una de las habilidades evaluables.
class _BehaviorButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final int points;
  final Color color;
  final bool isPositive;
  final bool isCustom;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _BehaviorButton({
    required this.title,
    required this.icon,
    required this.points,
    required this.color,
    required this.isPositive,
    this.isCustom = false,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ]
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isPositive ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isPositive ? '+$points' : '$points',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isPositive ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
        // Si el botón fue creado por el usuario (custom), muestra opciones (editar/borrar)
        if (isCustom)
          Positioned(
            top: 2,
            right: 2,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert, size: 18, color: Colors.grey),
              onSelected: (val) {
                if (val == 'edit') onEdit?.call();
                if (val == 'delete') onDelete?.call();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 16), SizedBox(width: 8), Text('Editar', style: TextStyle(fontSize: 13))])),
                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 16, color: Colors.red), SizedBox(width: 8), Text('Borrar', style: TextStyle(fontSize: 13, color: Colors.red))])),
              ],
            ),
          ),
      ],
    );
  }
}
