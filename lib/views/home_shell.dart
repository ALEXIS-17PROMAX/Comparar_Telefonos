import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../models/rotor_controller.dart';
import 'search_screen.dart';
import 'ruta_juego_screen.dart';
import 'temporizador_screen.dart';

const _navy = Color(0xFF1B2A4A);
const _gold = Color(0xFFC9A227);
const _cream = Color(0xFFF7F5F0);
const _slate = Color(0xFF5F6B7A);

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with SingleTickerProviderStateMixin {
  int _i = 0;
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    // Repinta cada cuadro para que el icono de la pestaña gire.
    _ticker = createTicker((_) => setState(() {}))..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rotor = context.watch<RotorController>();
    return Scaffold(
      backgroundColor: _cream,
      body: IndexedStack(
        index: _i,
        children: const [
          SearchScreen(),
          RutaJuegoScreen(),
          TemporizadorScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          indicatorColor: _gold.withOpacity(0.3),
          labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
                fontSize: 12,
                fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
                color: s.contains(WidgetState.selected) ? _navy : _slate,
              )),
        ),
        child: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (v) => setState(() => _i = v),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.phone_android_outlined),
              selectedIcon: Icon(Icons.phone_android, color: _navy),
              label: 'Teléfonos',
            ),
            const NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map, color: _navy),
              label: 'Ruta juego',
            ),
            NavigationDestination(
              icon: Transform.rotate(
                angle: rotor.girando ? rotor.angulo : 0,
                child: const Icon(Icons.crop_portrait),
              ),
              selectedIcon: Transform.rotate(
                angle: rotor.girando ? rotor.angulo : 0,
                child: const Icon(Icons.crop_portrait, color: _navy),
              ),
              label: 'Temporizador',
            ),
          ],
        ),
      ),
    );
  }
}