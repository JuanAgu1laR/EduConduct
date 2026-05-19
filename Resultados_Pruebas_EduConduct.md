# Resultados de Pruebas: EduConduct

A continuación se presentan los resultados de la ejecución de las pruebas unitarias y de integración (Widget tests) realizadas en el repositorio.

## 1. Pruebas Unitarias (Modelos de Datos)

Se escribieron pruebas para validar la lógica central de los modelos de datos de la aplicación.

**Archivo**: `test/student_test.dart`
- `[PASÓ]` - `Student default constructor has correct default values`: Verifica que al instanciar un alumno sin parámetros opcionales, se asuman valores por defecto seguros (0 puntos, comportamiento "Buena", listas vacías).
- `[PASÓ]` - `Student fromJson and toJson work correctly`: Verifica la serialización y deserialización correcta desde y hacia JSON, esencial para guardar los datos en SharedPreferences o Firestore.
- `[PASÓ]` - `Student copyWith works correctly`: Asegura que el método `copyWith` cree una nueva instancia inmutable modificando solo los campos indicados sin mutar el objeto original.

**Archivo**: `test/subject_test.dart`
- `[PASÓ]` - `Subject default constructor creates valid object`: Comprueba que una Clase o Materia se inicializa correctamente con su información (nombre, aula, color).
- `[PASÓ]` - `Subject fromJson and toJson work correctly`: Verifica que la conversión a JSON mantenga íntegros los datos de la materia y de la lista de alumnos internos.

## 2. Pruebas de Integración (Widget Tests)

Se actualizó la prueba de interfaz de usuario para verificar el ciclo de vida del montaje de la aplicación y la inyección de dependencias.

**Archivo**: `test/widget_test.dart`
- `[PASÓ]` - `App should render SplashScreen on startup`: 
  * Construye el widget principal `StudentBehaviorApp` encapsulado en un `ProviderScope` (Riverpod).
  * Verifica que la aplicación no lance excepciones (crashes) al inicializarse.
  * Comprueba que la primera pantalla inyectada en el árbol de widgets corresponde a `SplashScreen`.

## Resumen de Ejecución de Flutter Test

```text
00:00 +0: loading C:/Users/Juan David/Documents/student_behavior_app/test/student_test.dart
00:00 +0: C:/Users/Juan David/Documents/student_behavior_app/test/student_test.dart: Student Model Tests Student default constructor has correct default values
00:00 +1: C:/Users/Juan David/Documents/student_behavior_app/test/student_test.dart: Student Model Tests Student fromJson and toJson work correctly
00:00 +2: C:/Users/Juan David/Documents/student_behavior_app/test/student_test.dart: Student Model Tests Student copyWith works correctly
00:00 +3: C:/Users/Juan David/Documents/student_behavior_app/test/subject_test.dart: Subject Model Tests Subject default constructor creates valid object
00:00 +4: C:/Users/Juan David/Documents/student_behavior_app/test/subject_test.dart: Subject Model Tests Subject fromJson and toJson work correctly
00:15 +5: C:/Users/Juan David/Documents/student_behavior_app/test/widget_test.dart: App should render SplashScreen on startup
00:16 +6: All tests passed!
```

**Estado Final**: Éxito (Exit code: 0). Todas las pruebas ejecutadas (6/6) pasaron sin errores.
