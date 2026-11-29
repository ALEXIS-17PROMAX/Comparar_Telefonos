import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'search_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _navy = Color(0xFF1A2B4C);
  static const _navyDark = Color(0xFF0F1B33);
  static const _gold = Color(0xFFE0B04A);

  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final _auth = AuthService();

  bool _registro = false;
  bool _ver = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_registro && _pass.text != _pass2.text) {
      setState(() => _error = 'Las contraseñas no coinciden.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    final err = _registro
        ? await _auth.register(_user.text, _pass.text)
        : await _auth.login(_user.text, _pass.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _error = err;
        _cargando = false;
      });
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
      (route) => false,
    );
  }

  InputDecoration _dec(String label, IconData icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _navy),
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const Icon(Icons.compare_arrows_rounded, size: 48, color: _navy),
                const SizedBox(height: 12),
                Text(
                  _registro ? 'Crea tu cuenta' : 'Bienvenido de nuevo',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _navy),
                ),
                const SizedBox(height: 6),
                Text(
                  _registro ? 'Regístrate para guardar tus comparaciones.' : 'Inicia sesión para continuar.',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                TextField(controller: _user, decoration: _dec('Usuario', Icons.person_outline)),
                const SizedBox(height: 14),
                TextField(
                  controller: _pass,
                  obscureText: !_ver,
                  decoration: _dec(
                    'Contraseña',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(_ver ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _ver = !_ver),
                    ),
                  ),
                ),
                if (_registro) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pass2,
                    obscureText: !_ver,
                    decoration: _dec('Repite la contraseña', Icons.lock_outline),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Color(0xFFC62828))),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: _navyDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _cargando ? null : _enviar,
                    child: Text(
                      _registro ? 'Crear cuenta' : 'Iniciar sesión',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() {
                    _registro = !_registro;
                    _error = null;
                  }),
                  child: Text(
                    _registro ? '¿Ya tienes cuenta? Inicia sesión' : '¿No tienes cuenta? Regístrate',
                    style: const TextStyle(color: _navy),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}