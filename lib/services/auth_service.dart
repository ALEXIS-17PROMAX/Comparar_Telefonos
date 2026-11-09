import 'dart:convert';
import 'dart:io';
import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Usuarios con el formato: {"id": 1, "username": "x", "hash_pwd": "$2y$..."}
/// - assets/users.json -> usuarios iniciales (solo lectura)
/// - iPhone / Windows  -> archivo users.json dentro de la carpeta de la app
/// - Web (Edge)        -> almacenamiento del navegador
class AuthService {
  static const _kUsers = 'users_json'; // solo web
  static const _kSession = 'session_user';
  static const _adminUser = 'admin';
  static const _adminPass = 'admin123';

  Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}users.json');
  }

  Future<List<Map<String, dynamic>>> _seed() async {
    try {
      final raw = await rootBundle.loadString('assets/users.json');
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _saved() async {
    try {
      String? raw;
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        raw = prefs.getString(_kUsers);
      } else {
        final f = await _archivo();
        if (await f.exists()) raw = await f.readAsString();
      }
      if (raw == null || raw.trim().isEmpty) return [];
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeSaved(List<Map<String, dynamic>> users) async {
    final texto = const JsonEncoder.withIndent('  ').convert(users);
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kUsers, texto);
    } else {
      final f = await _archivo();
      await f.writeAsString(texto);
      debugPrint('users.json guardado en: ${f.path}');
    }
  }

  Future<List<Map<String, dynamic>>> allUsers() async =>
      [...await _seed(), ...await _saved()];

  bool _check(String pass, String hash) {
    try {
      return BCrypt.checkpw(pass, hash.replaceFirst(r'$2y$', r'$2b$'));
    } catch (_) {
      return false;
    }
  }

  Future<String?> register(String username, String password) async {
    final u = username.trim().toLowerCase();
    if (u.length < 3) return 'El usuario debe tener al menos 3 caracteres.';
    if (password.length < 6) return 'La contraseña debe tener al menos 6 caracteres.';
    if (u == _adminUser) return 'Ese nombre de usuario no está disponible.';

    final todos = await allUsers();
    if (todos.any((x) => (x['username'] ?? '').toString().toLowerCase() == u)) {
      return 'Ese usuario ya existe.';
    }

    var nextId = 1;
    for (final x in todos) {
      final id = x['id'];
      if (id is int && id >= nextId) nextId = id + 1;
    }

    final saved = await _saved();
    saved.add({
      'id': nextId,
      'username': u,
      'hash_pwd': BCrypt.hashpw(password, BCrypt.gensalt()),
    });
    await _writeSaved(saved);
    await _setSession(u);
    return null;
  }

  Future<String?> login(String username, String password) async {
    final u = username.trim().toLowerCase();
    if (u == _adminUser && password == _adminPass) {
      await _setSession(u);
      return null;
    }
    final todos = await allUsers();
    for (final x in todos) {
      if ((x['username'] ?? '').toString().toLowerCase() == u &&
          _check(password, (x['hash_pwd'] ?? '').toString())) {
        await _setSession(u);
        return null;
      }
    }
    return 'Usuario o contraseña incorrectos.';
  }

  Future<void> _setSession(String u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSession, u);
  }

  Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kSession);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
  }
}