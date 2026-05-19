import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio responsable de manejar la autenticación y gestión de usuarios
/// de manera local utilizando [SharedPreferences].
class AuthService {
  /// Clave para almacenar el diccionario de usuarios registrados.
  static const String _usersKey = 'educonduct_users';
  
  /// Clave para almacenar el email del usuario activo en la sesión actual.
  static const String _sessionKey = 'educonduct_session_email';

  /// Registra un nuevo usuario en la base de datos local.
  /// Devuelve [true] si el registro fue exitoso, o [false] si el email ya existe.
  Future<bool> register(String email, String password, Map<String, dynamic> extraData) async {
    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    Map<String, dynamic> users = usersJson != null ? jsonDecode(usersJson) : {};

    if (users.containsKey(email)) return false; // El usuario ya existe

    users[email] = {
      'password': password,
      ...extraData,
    };

    await prefs.setString(_usersKey, jsonEncode(users));
    return true;
  }

  /// Verifica si un correo electrónico (o identificador) existe en los registros locales.
  Future<bool> verifyUser(String identifier) async {
    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return false;

    Map<String, dynamic> users = jsonDecode(usersJson);
    return users.containsKey(identifier);
  }

  /// Restablece la contraseña de un usuario existente.
  /// Devuelve [true] si el cambio fue exitoso, o [false] si el usuario no fue encontrado.
  Future<bool> resetPassword(String email, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return false;

    Map<String, dynamic> users = jsonDecode(usersJson);
    if (users.containsKey(email)) {
      users[email]['password'] = newPassword;
      await prefs.setString(_usersKey, jsonEncode(users));
      return true;
    }
    return false;
  }

  /// Inicia sesión verificando las credenciales.
  /// Devuelve [true] si el inicio de sesión es exitoso y guarda la sesión.
  Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return false;

    Map<String, dynamic> users = jsonDecode(usersJson);
    if (users.containsKey(email) && users[email]['password'] == password) {
      await prefs.setString(_sessionKey, email);
      return true;
    }
    return false;
  }

  /// Cierra la sesión actual eliminando la clave de sesión activa.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  /// Obtiene el correo electrónico del usuario activo actualmente.
  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  /// Obtiene todos los datos (perfil, nombre, configuraciones) del usuario activo.
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final email = await getCurrentUserEmail();
    if (email == null) return null;

    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return null;

    Map<String, dynamic> users = jsonDecode(usersJson);
    return users[email];
  }

  /// Actualiza la información del perfil del usuario activo.
  Future<void> updateCurrentUserData(Map<String, dynamic> newData) async {
    final email = await getCurrentUserEmail();
    if (email == null) return;

    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return;

    Map<String, dynamic> users = jsonDecode(usersJson);
    if (users.containsKey(email)) {
      users[email] = {
        ...users[email],
        ...newData,
      };
      await prefs.setString(_usersKey, jsonEncode(users));
    }
  }

  /// Comprueba si existe una sesión activa (el usuario está logueado).
  Future<bool> isLoggedIn() async {
    final email = await getCurrentUserEmail();
    return email != null;
  }
}
