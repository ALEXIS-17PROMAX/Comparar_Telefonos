import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/comparison_viewmodel.dart';

const _navy = Color(0xFF1B2A4A);
const _navyDark = Color(0xFF0D1626);
const _gold = Color(0xFFC9A227);
const _goldSoft = Color(0xFFFBF1D8);
const _cream = Color(0xFFF7F5F0);
const _slate = Color(0xFF5F6B7A);
const _border = Color(0xFFE3E0D8);
const _green = Color(0xFF1D9E75);

double? _extractNumber(String value) {
  final match = RegExp(r'[\d.]+').firstMatch(value);
  if (match == null) return null;
  return double.tryParse(match.group(0)!);
}

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ComparisonViewModel>();
    final a = vm.phoneA;
    final b = vm.phoneB;

    if (a == null || b == null) {
      return Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
          title: const Text('Comparación'),
          backgroundColor: _navy,
          foregroundColor: _cream,
        ),
        body: const Center(
          child: Text(
            'No hay teléfonos seleccionados para comparar.',
            style: TextStyle(color: _slate),
          ),
        ),
      );
    }

    // Combinar secciones y especificaciones únicas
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

    // Lógica de puntuación / algoritmo de veredicto
    int scoreA = 0, scoreB = 0;
    bool discontinuedA = false, discontinuedB = false;

    for (final entry in combined.entries) {
      for (final key in entry.value) {
        final va = a.valueFor(key);
        final vb = b.valueFor(key);
        final lowerKey = key.toLowerCase();

        if (lowerKey.contains('announced')) {
          final yearA = RegExp(r'(19|20)\d{2}').firstMatch(va)?.group(0);
          final yearB = RegExp(r'(19|20)\d{2}').firstMatch(vb)?.group(0);
          if (yearA != null && yearB != null) {
            final ya = int.parse(yearA), yb = int.parse(yearB);
            if (ya > yb) {
              scoreA += 5;
            } else if (yb > ya) {
              scoreB += 5;
            }
          }
        }

        if (lowerKey.contains('status')) {
          if (va.toLowerCase().contains('discontinued')) discontinuedA = true;
          if (vb.toLowerCase().contains('discontinued')) discontinuedB = true;
        }

        final numA = _extractNumber(va);
        final numB = _extractNumber(vb);
        if (numA != null && numB != null) {
          if (numA > numB) {
            scoreA++;
          } else if (numB > numA) {
            scoreB++;
          }
        }
      }
    }
    if (discontinuedA && !discontinuedB) scoreB += 10;
    if (discontinuedB && !discontinuedA) scoreA += 10;

    String verdictText;
    if (scoreA == scoreB) {
      verdictText = 'Están muy parejos según esta comparación.';
    } else {
      final winnerName = scoreA > scoreB ? a.name : b.name;
      verdictText = '$winnerName parece la mejor opción hoy.';
    }

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Comparación'),
        backgroundColor: _navy,
        foregroundColor: _cream,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Nombres de los teléfonos enfrentados
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    a.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: _navy,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: const BoxDecoration(
                    color: _goldSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    'VS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _gold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    b.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: _navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tarjeta de Veredicto
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gold, width: 1.2),
              boxShadow: const [
                BoxShadow(color: Color(0x0F1B2A4A), blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded, color: _gold, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        verdictText,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: _navy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cálculo simple: compara cuántas especificaciones numéricas gana cada uno, y da peso extra si uno es más reciente o si el otro ya fue descontinuado. No es un benchmark oficial.',
                  style: TextStyle(fontSize: 12, color: _slate, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Lista de especificaciones agrupadas por sección
          for (final entry in combined.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 6),
              child: Text(
                entry.key.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 1.1,
                  color: _navy,
                ),
              ),
            ),
            const Divider(height: 1, color: _border),
            const SizedBox(height: 4),
            for (final key in entry.value)
              _SpecRow(
                label: key,
                valueA: a.valueFor(key),
                valueB: b.valueFor(key),
              ),
          ],
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String valueA;
  final String valueB;

  const _SpecRow({
    required this.label,
    required this.valueA,
    required this.valueB,
  });

  @override
  Widget build(BuildContext context) {
    final numA = _extractNumber(valueA);
    final numB = _extractNumber(valueB);
    final aWins = numA != null && numB != null && numA > numB;
    final bWins = numA != null && numB != null && numB > numA;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: _slate, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  valueA.isEmpty ? '-' : valueA,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: aWins ? FontWeight.bold : FontWeight.normal,
                    color: aWins ? _green : _navyDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  valueB.isEmpty ? '-' : valueB,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: bWins ? FontWeight.bold : FontWeight.normal,
                    color: bWins ? _green : _navyDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}