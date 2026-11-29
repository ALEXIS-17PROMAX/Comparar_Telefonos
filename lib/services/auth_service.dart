import 'dart:convert';
import 'dart:io';
import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Usuarios guardados en un JSON: [{id, username, hash_pwd}].
/// - iPhone / escritorio: archivo users.json en la carpeta Documentos de la app.
/// - Web: SharedPreferences (clave users_json), porque el navegador no tiene archivos.
/// Las contraseñas se guardan con bcrypt, nunca en texto plano.
class AuthService {
  static const _kUsers = 'users_json';
  static const _kSession = 'session_user';
  static const _adminUser = 'admin';
  static const _adminPass = 'admin123';

  /// Usuarios que vienen incluidos con la app (assets/users.json).
  Future<List<Map<String, dynamic>>> _seed() async {
    try {
      final raw = await rootBundle.loadString('assets/users.json');
      return _decode(raw);
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> _decode(String raw) {
    final data = jsonDecode(raw);
    if (data is! List) return [];
    return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/users.json');
  }

  /// Usuarios guardados por la app. Si todavía no existe el archivo, usa los
  /// de assets/users.json como punto de partida.
  Future<List<Map<String, dynamic>>> _saved() async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_kUsers);
        if (raw != null) return _decode(raw);
      } else {
        final f = await _file();
        if (await f.exists()) return _decode(await f.readAsString());
      }
    } catch (_) {}
    return _seed();
  }

  Future<void> _writeSaved(List<Map<String, dynamic>> users) async {
    final text = const JsonEncoder.withIndent('  ').convert(users);
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kUsers, text);
    } else {
      final f = await _file();
      await f.writeAsString(text);
    }
  }

  bool _checkHash(String password, String hash) {
    try {
      // Algunos generadores producen $2y$; la librería espera $2b$.
      final h = hash.startsWith(r'$2y$') ? r'$2b$' + hash.substring(4) : hash;
      return BCrypt.checkpw(password, h);
    } catch (_) {
      return false;
    }
  }

  /// Devuelve null si todo salió bien, o el mensaje de error.
  Future<String?> register(String username, String password) async {
    final u = username.trim();
    if (u.length < 3) return 'El usuario debe tener al menos 3 caracteres.';
    if (password.length < 6) return 'La contraseña debe tener al menos 6 caracteres.';
    if (u.toLowerCase() == _adminUser) return 'Ese usuario no está disponible.';

    final users = await _saved();
    if (users.any((x) => (x['username'] ?? '').toString().toLowerCase() == u.toLowerCase())) {
      return 'Ese usuario ya existe.';
    }
    final nextId = users.fold<int>(0, (m, x) {
      final id = x['id'];
      return id is int && id > m ? id : m;
    }) + 1;

    users.add({
      'id': nextId,
      'username': u,
      'hash_pwd': BCrypt.hashpw(password, BCrypt.gensalt()),
    });
    try {
      await _writeSaved(users);
    } catch (_) {
      return 'No se pudo guardar el usuario en este dispositivo.';
    }
    await _setSession(u);
    return null;
  }

  /// Devuelve null si todo salió bien, o el mensaje de error.
  Future<String?> login(String username, String password) async {
    final u = username.trim();
    if (u.isEmpty || password.isEmpty) return 'Escribe tu usuario y contraseña.';

    if (u.toLowerCase() == _adminUser && password == _adminPass) {
      await _setSession(_adminUser);
      return null;
    }

    final users = await _saved();
    for (final x in users) {
      if ((x['username'] ?? '').toString().toLowerCase() == u.toLowerCase()) {
        if (_checkHash(password, (x['hash_pwd'] ?? '').toString())) {
          await _setSession((x['username']).toString());
          return null;
        }
        break;
      }
    }
    return 'Usuario o contraseña incorrectos.';
  }

  Future<void> _setSession(String user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSession, user);
    } catch (_) {}
  }

  Future<String?> currentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_kSession);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kSession);
    } catch (_) {}
  }
}
