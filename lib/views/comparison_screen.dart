import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/comparison_viewmodel.dart';
import '../models/phone_specs.dart';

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
    final a = vm.phoneA!;
    final b = vm.phoneB!;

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
      appBar: AppBar(title: const Text('Comparación')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: Text(a.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              const SizedBox(width: 12),
              Expanded(child: Text(b.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.indigo.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(verdictText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Cálculo simple: compara cuántas especificaciones numéricas gana cada uno, y da peso extra si uno es más reciente o si el otro ya fue descontinuado. No es un benchmark oficial.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final entry in combined.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const Divider(height: 1),
            for (final key in entry.value)
              _SpecRow(label: key, valueA: a.valueFor(key), valueB: b.valueFor(key)),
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
  const _SpecRow({required this.label, required this.valueA, required this.valueB});

  @override
  Widget build(BuildContext context) {
    final numA = _extractNumber(valueA);
    final numB = _extractNumber(valueB);
    final aWins = numA != null && numB != null && numA > numB;
    final bWins = numA != null && numB != null && numB > numA;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(valueA, style: TextStyle(fontWeight: aWins ? FontWeight.bold : FontWeight.normal, color: aWins ? Colors.green.shade700 : null))),
              Expanded(child: Text(valueB, style: TextStyle(fontWeight: bWins ? FontWeight.bold : FontWeight.normal, color: bWins ? Colors.green.shade700 : null))),
            ],
          ),
        ],
      ),
    );
  }
}