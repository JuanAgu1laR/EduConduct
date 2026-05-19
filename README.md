# EduConduct (student_behavior_app)

EduConduct es una aplicación móvil desarrollada en Flutter diseñada específicamente para docentes. Su objetivo principal es facilitar la evaluación continua, el seguimiento del comportamiento estudiantil y la gestión académica eficiente de una manera ágil y offline-first.

## Características Principales

*   **Gestión de Clases y Estudiantes**: Permite crear, editar y eliminar grupos de clase y registrar perfiles individuales de estudiantes de manera local.
*   **Evaluación Dinámica**: Cuenta con una "Hoja de Evaluación" optimizada para calificar habilidades conductuales y participaciones de los alumnos de manera secuencial y rápida durante la clase.
*   **Personalización de Habilidades**: Los docentes pueden definir y personalizar qué habilidades o aspectos del comportamiento desean evaluar.
*   **Generación de Reportes**: Incluye un dashboard interactivo y generación de archivos PDF para impresión o entrega a padres de familia.
*   **Diseño Offline-First**: La mayoría de la información y registros se guarda localmente en el dispositivo (`SharedPreferences`) para no depender de una conexión a internet constante.
*   **Modo Oscuro**: Soporte nativo para modo oscuro y claro adaptándose a la preferencia del sistema.

## Tecnologías Utilizadas

*   **Flutter & Dart**: Framework principal para el desarrollo multiplataforma (Android/iOS).
*   **Riverpod**: Gestor de estado reactivo y seguro.
*   **SharedPreferences**: Almacenamiento local de datos estructurados.
*   **Fl_Chart**: Visualización gráfica de estadísticas.
*   **Pdf & Printing**: Motor para creación y exportación de reportes documentales.
*   **Firebase** (Core/Auth/Firestore): Preparación base para escalabilidad y almacenamiento en la nube en futuras versiones premium.

## Empezando

Este proyecto requiere el SDK de Flutter (^3.7.2).

1.  Clona el repositorio.
2.  Ejecuta `flutter pub get` para descargar las dependencias.
3.  Conecta tu dispositivo o inicia un emulador.
4.  Ejecuta `flutter run` para iniciar la aplicación.

Para la compilación de producción en Android (App Bundle), utiliza el comando:
`flutter build appbundle --no-tree-shake-icons`
