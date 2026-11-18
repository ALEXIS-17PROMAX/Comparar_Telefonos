import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda el estado del rectángulo giratorio. Vive en un Provider por encima
/// de todas las pantallas, así que sigue girando aunque cambies de pestaña.
class RotorController extends ChangeNotifier {
  static const _kPeriodo = 'rotor_periodo_s';

  final Stopwatch _reloj = Stopwatch()..start();
  double _periodo = 5; // segundos por vuelta completa
  double _anguloBase = 0;
  double _tBase = 0;
  bool _girando = true;

  double get periodo => _periodo;
  bool get girando => _girando;

  double get _ahora => _reloj.elapsedMicroseconds / 1e6;

  double get angulo {
    if (!_girando) return _anguloBase;
    return _anguloBase + (_ahora - _tBase) / _periodo * 2 * math.pi;
  }

  int get vueltas => (angulo / (2 * math.pi)).floor();

  void _fijar() {
    _anguloBase = angulo;
    _tBase = _ahora;
  }

  void setPeriodo(double segundos) {
    _fijar();
    _periodo = segundos.clamp(0.5, 120.0).toDouble();
    notifyListeners();
  }

  void alternar() {
    _fijar();
    _girando = !_girando;
    notifyListeners();
  }

  void reiniciar() {
    _anguloBase = 0;
    _tBase = _ahora;
    notifyListeners();
  }

  Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      final v = p.getDouble(_kPeriodo);
      if (v != null) _periodo = v;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> guardar() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setDouble(_kPeriodo, _periodo);
    } catch (_) {}
  }
}