import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ruta_planner.dart';

const _navy = Color(0xFF1B2A4A);
const _navyDark = Color(0xFF0D1626);
const _gold = Color(0xFFC9A227);
const _cream = Color(0xFFF7F5F0);
const _slate = Color(0xFF5F6B7A);
const _border = Color(0xFFE3E0D8);

enum _Modo { ubicarme, editar }

/// Pantalla "Ruta juego": marca dónde estás en el mapa y calcula el camino
/// más corto para abrir la cantidad de cofres que elijas.
class RutaJuegoScreen extends StatefulWidget {
  const RutaJuegoScreen({super.key});

  @override
  State<RutaJuegoScreen> createState() => _RutaJuegoScreenState();
}

class _RutaJuegoScreenState extends State<RutaJuegoScreen> {
  static const _kCofres = 'cofres_editados_json';

  List<Punto> _cofres = [];
  Punto? _yo;
  List<Punto> _ruta = [];
  _Modo _modo = _Modo.ubicarme;
  double _cantidad = 10;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar({bool original = false}) async {
    var lista = <Punto>[];
    try {
      String? raw;
      if (!original) {
        final prefs = await SharedPreferences.getInstance();
        raw = prefs.getString(_kCofres);
      }
      raw ??= await rootBundle.loadString('assets/cofres.json');
      lista = (jsonDecode(raw) as List)
          .map((e) => Punto((e['x'] as num).toDouble(), (e['y'] as num).toDouble()))
          .toList();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _cofres = lista;
      _ruta = [];
      _cargando = false;
    });
  }

  Future<void> _guardarCofres() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = jsonEncode(_cofres.map((c) => {'x': c.x, 'y': c.y}).toList());
      await prefs.setString(_kCofres, texto);
    } catch (_) {}
  }

  Future<void> _restablecer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kCofres);
    } catch (_) {}
    await _cargar(original: true);
  }

  void _onTap(TapDownDetails d, Size size) {
    final p = Punto(
      (d.localPosition.dx / size.width).clamp(0.0, 1.0),
      (d.localPosition.dy / size.height).clamp(0.0, 1.0),
    );
    setState(() {
      if (_modo == _Modo.ubicarme) {
        _yo = p;
        _ruta = [];
      } else {
        final i = _cofres.indexWhere((c) => RutaPlanner.dist(c, p) < 7);
        if (i >= 0) {
          _cofres = [..._cofres]..removeAt(i);
        } else {
          _cofres = [..._cofres, p];
        }
        _ruta = [];
      }
    });
    if (_modo == _Modo.editar) _guardarCofres();
  }

  void _calcular() {
    final yo = _yo;
    if (yo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero toca el mapa para marcar dónde estás.')),
      );
      return;
    }
    setState(() {
      _ruta = RutaPlanner.calcular(yo, _cofres, _cantidad.round());
    });
  }

  String _formatoTiempo(double seg) {
    final total = seg.round();
    final m = total ~/ 60;
    final s = total % 60;
    return m > 0 ? '$m min $s s' : '$s s';
  }

  @override
  Widget build(BuildContext context) {
    final maxCofres = math.max(1, _cofres.length);
    final cantidad = _cantidad.clamp(1.0, maxCofres.toDouble()).toDouble();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: _cream,
        title: const Text('Ruta juego', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: _navy))
          : Column(
              children: [
                Expanded(
                  child: Container(
                    color: _navyDark,
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 6,
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: kMapaAncho / kMapaAlto,
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final size = Size(box.maxWidth, box.maxHeight);
                              return GestureDetector(
                                onTapDown: (d) => _onTap(d, size),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.asset('assets/mapa_cofres.png', fit: BoxFit.fill),
                                    CustomPaint(
                                      painter: _MapaPainter(
                                        cofres: _cofres,
                                        yo: _yo,
                                        ruta: _ruta,
                                        mostrarCofres: _modo == _Modo.editar,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _panel(maxCofres, cantidad),
              ],
            ),
    );
  }

  Widget _panel(int maxCofres, double cantidad) {
    final yo = _yo;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<_Modo>(
              segments: const <ButtonSegment<_Modo>>[
                ButtonSegment(
                  value: _Modo.ubicarme,
                  icon: Icon(Icons.my_location, size: 18),
                  label: Text('Ubicarme'),
                ),
                ButtonSegment(
                  value: _Modo.editar,
                  icon: Icon(Icons.edit_location_alt_outlined, size: 18),
                  label: Text('Editar cofres'),
                ),
              ],
              selected: {_modo},
              onSelectionChanged: (s) => setState(() => _modo = s.first),
            ),
            const SizedBox(height: 8),
            if (_modo == _Modo.ubicarme)
              Text(
                yo == null
                    ? 'Toca el mapa para marcar dónde caíste.'
                    : 'Toca otro punto si te moviste. Pellizca para hacer zoom.',
                style: const TextStyle(fontSize: 12, color: _slate),
              )
            else
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Toca el mapa para agregar un cofre. Toca uno existente para quitarlo.',
                      style: TextStyle(fontSize: 12, color: _slate),
                    ),
                  ),
                  TextButton(onPressed: _restablecer, child: const Text('Restablecer')),
                ],
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Text('Cofres a abrir',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _navy)),
                Expanded(
                  child: Slider(
                    value: cantidad,
                    min: 1,
                    max: maxCofres.toDouble(),
                    divisions: maxCofres > 1 ? maxCofres - 1 : null,
                    activeColor: _navy,
                    label: cantidad.round().toString(),
                    onChanged: (v) => setState(() {
                      _cantidad = v;
                      _ruta = [];
                    }),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${cantidad.round()}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w800, color: _navy),
                  ),
                ),
              ],
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _navyDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _calcular,
                icon: const Icon(Icons.route),
                label: const Text('Calcular ruta',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
            if (yo != null && _ruta.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '${_ruta.length} cofres · '
                '≈ ${(RutaPlanner.largo(yo, _ruta) * kMetrosPorPixel).round()} m · '
                '≈ ${_formatoTiempo(RutaPlanner.segundos(yo, _ruta))}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _navy),
              ),
              const SizedBox(height: 2),
              const Text(
                'Tiempo y distancia son estimaciones. Sigue los números en orden.',
                style: TextStyle(fontSize: 11, color: _slate),
              ),
            ],
            const SizedBox(height: 6),
            const Text(
              'Mapa de referencia: Jorge_Most. Tus cofres se guardan en este dispositivo.',
              style: TextStyle(fontSize: 10, color: _slate),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapaPainter extends CustomPainter {
  final List<Punto> cofres;
  final Punto? yo;
  final List<Punto> ruta;
  final bool mostrarCofres;

  _MapaPainter({
    required this.cofres,
    required this.yo,
    required this.ruta,
    required this.mostrarCofres,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Offset o(Punto p) => Offset(p.x * size.width, p.y * size.height);
    final u = size.width / 387; // unidad: 1 píxel del mapa original

    if (mostrarCofres) {
      final relleno = Paint()..color = const Color(0xCCFFFFFF);
      final borde = Paint()
        ..color = _navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * u;
      for (final c in cofres) {
        canvas.drawCircle(o(c), 4 * u, relleno);
        canvas.drawCircle(o(c), 4 * u, borde);
      }
    }

    final inicio = yo;
    if (inicio != null && ruta.isNotEmpty) {
      final camino = Path()..moveTo(o(inicio).dx, o(inicio).dy);
      for (final p in ruta) {
        camino.lineTo(o(p).dx, o(p).dy);
      }
      canvas.drawPath(
        camino,
        Paint()
          ..color = const Color(0xFF000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2 * u
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        camino,
        Paint()
          ..color = const Color(0xFF00E5FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * u
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

      for (var i = 0; i < ruta.length; i++) {
        final c = o(ruta[i]);
        final r = 6.5 * u;
        canvas.drawCircle(c, r, Paint()..color = _navy);
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = _gold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2 * u,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: TextStyle(
              color: Colors.white,
              fontSize: (i + 1) > 9 ? 6.2 * u : 7.5 * u,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
      }
    }

    if (inicio != null) {
      final c = o(inicio);
      canvas.drawCircle(c, 11 * u, Paint()..color = const Color(0x552979FF));
      canvas.drawCircle(c, 6.5 * u, Paint()..color = const Color(0xFF2979FF));
      canvas.drawCircle(
        c,
        6.5 * u,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * u,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MapaPainter old) => true;
}
