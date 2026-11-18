import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../models/rotor_controller.dart';

const _navy = Color(0xFF1B2A4A);
const _gold = Color(0xFFC9A227);
const _cream = Color(0xFFF7F5F0);
const _slate = Color(0xFF5F6B7A);

class TemporizadorScreen extends StatefulWidget {
  const TemporizadorScreen({super.key});

  @override
  State<TemporizadorScreen> createState() => _TemporizadorScreenState();
}

class _TemporizadorScreenState extends State<TemporizadorScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => setState(() {}))..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.read<RotorController>();
    final seg = r.periodo;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text('Temporizador'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Transform.rotate(
                angle: r.angulo,
                child: Container(
                  width: 120,
                  height: 180,
                  decoration: BoxDecoration(
                    color: _navy,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _gold, width: 3),
                    boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black26)],
                  ),
                  alignment: Alignment.topCenter,
                  padding: const EdgeInsets.only(top: 10),
                  child: const Icon(Icons.arrow_drop_up, color: _gold, size: 36),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: [
                Text('Vueltas: ${r.vueltas}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('1 vuelta cada ${seg.toStringAsFixed(1)} s',
                    style: const TextStyle(color: _slate)),
                Slider(
                  value: seg.clamp(0.5, 60.0).toDouble(),
                  min: 0.5,
                  max: 60,
                  divisions: 119,
                  activeColor: _gold,
                  label: '${seg.toStringAsFixed(1)} s',
                  onChanged: (v) {
                    r.setPeriodo(v);
                    setState(() {});
                  },
                  onChangeEnd: (_) => r.guardar(),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in const [1.0, 5.0, 10.0, 30.0, 60.0])
                      ActionChip(
                        label: Text('${s.toInt()} s'),
                        onPressed: () {
                          r.setPeriodo(s);
                          r.guardar();
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _navy),
                      onPressed: () {
                        r.alternar();
                        setState(() {});
                      },
                      icon: Icon(r.girando ? Icons.pause : Icons.play_arrow),
                      label: Text(r.girando ? 'Pausar' : 'Seguir'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () {
                        r.reiniciar();
                        setState(() {});
                      },
                      child: const Text('Reiniciar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}