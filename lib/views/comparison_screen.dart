import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/phone_specs.dart';
import '../viewmodels/comparison_viewmodel.dart';
import 'search_screen.dart';

const _navy = Color(0xFF1B2A4A);
const _navyDark = Color(0xFF0D1626);
const _gold = Color(0xFFC9A227);
const _goldSoft = Color(0xFFFBF1D8);
const _cream = Color(0xFFF7F5F0);
const _slate = Color(0xFF5F6B7A);
const _border = Color(0xFFE3E0D8);
const _green = Color(0xFF1D9E75);

/// Campos donde "más es mejor" y tiene sentido comparar el número.
bool _masEsMejor(String campo) {
  final c = campo.toLowerCase();
  return c.contains('ram') ||
      c.contains('refresh') ||
      c.contains('battery capacity') ||
      c.contains('camera resolution');
}

/// Mayor número que aparece en el texto (ej. "4 / 6 / 8 GB" -> 8).
double? _numero(String v) {
  final m = RegExp(r'\d+(\.\d+)?').allMatches(v);
  double? mejor;
  for (final x in m) {
    final n = double.tryParse(x.group(0)!);
    if (n != null && (mejor == null || n > mejor)) mejor = n;
  }
  return mejor;
}

/// 1 = gana A, 2 = gana B, 0 = empate o no comparable.
int _ganador(String campo, String a, String b) {
  if (!_masEsMejor(campo)) return 0;
  final na = _numero(a), nb = _numero(b);
  if (na == null || nb == null || na == nb) return 0;
  return na > nb ? 1 : 2;
}

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ComparisonViewModel>();
    final a = vm.phoneA;
    final b = vm.phoneB;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: _cream,
        title: const Text('Comparación', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: (a == null || b == null)
          ? const Center(child: Text('Elige los dos teléfonos para comparar.'))
          : _contenido(context, a, b),
    );
  }

  Widget _contenido(BuildContext context, PhoneSpecs a, PhoneSpecs b) {
    // Secciones en el orden en que aparecen, con la unión de campos de ambos.
    final Map<String, List<String>> combined = {};
    for (final phone in [a, b]) {
      for (final section in phone.sections) {
        combined.putIfAbsent(section.title, () => []);
        for (final key in section.specs.keys) {
          if (!combined[section.title]!.contains(key)) {
            combined[section.title]!.add(key);
          }
        }
      }
    }

    // La nota de "datos de ejemplo" se muestra una sola vez, como aviso.
    final sinConexion = combined.containsKey('Aviso');
    combined.remove('Aviso');

    var ganaA = 0, ganaB = 0;
    for (final e in combined.entries) {
      for (final k in e.value) {
        final g = _ganador(k, a.valueFor(k), b.valueFor(k));
        if (g == 1) ganaA++;
        if (g == 2) ganaB++;
      }
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_navy, _navyDark]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _nombre('A', a.name)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('VS',
                            style: TextStyle(
                                color: _gold, fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                      Expanded(child: _nombre('B', b.name)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      ganaA == ganaB
                          ? 'Empate en lo comparable ($ganaA - $ganaB)'
                          : ganaA > ganaB
                              ? 'Gana A en $ganaA de ${ganaA + ganaB} aspectos'
                              : 'Gana B en $ganaB de ${ganaA + ganaB} aspectos',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: _cream, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            if (sinConexion) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _goldSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: _navy),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Datos de ejemplo (modo sin conexión): son aproximados y no vienen de la API en vivo.',
                        style: TextStyle(fontSize: 12, color: _navy),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                'Se resalta en verde el mayor valor de RAM, frecuencia, batería y cámara.',
                style: TextStyle(fontSize: 11, color: _slate),
              ),
            ),
            for (final e in combined.entries) ...[
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                      child: Text(e.key.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                              color: _gold)),
                    ),
                    for (final k in e.value) ...[
                      const Divider(height: 1, color: _border),
                      _Fila(campo: k, a: a.valueFor(k), b: b.valueFor(k)),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _navyDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  // Limpia las dos selecciones y abre la búsqueda desde cero.
                  context.read<ComparisonViewModel>().reset();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.compare_arrows_rounded),
                label: const Text(
                  'Comparar otros modelos',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nombre(String letra, String nombre) {
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: letra == 'A' ? _cream : _goldSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(letra,
              style: const TextStyle(fontWeight: FontWeight.w800, color: _navy)),
        ),
        const SizedBox(height: 6),
        Text(nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: _cream, fontWeight: FontWeight.w800, fontSize: 15)),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  final String campo;
  final String a;
  final String b;
  const _Fila({required this.campo, required this.a, required this.b});

  @override
  Widget build(BuildContext context) {
    final g = _ganador(campo, a, b);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(campo, style: const TextStyle(fontSize: 11, color: _slate)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _valor(a, g == 1)),
              const SizedBox(width: 10),
              Expanded(child: _valor(b, g == 2)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _valor(String v, bool gana) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: gana ? const Color(0x1A1D9E75) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (gana) ...[
            const Icon(Icons.check_circle, size: 14, color: _green),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              v,
              style: TextStyle(
                fontSize: 13,
                fontWeight: gana ? FontWeight.w800 : FontWeight.w500,
                color: gana ? _green : _navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}