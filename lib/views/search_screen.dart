import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../viewmodels/comparison_viewmodel.dart';
import 'comparison_screen.dart';
import 'hola_mundo_screen.dart';
import 'login_screen.dart';
import 'ruta_juego_screen.dart';


const _navy = Color(0xFF1B2A4A);
const _navyDark = Color(0xFF0D1626);
const _gold = Color(0xFFC9A227);
const _goldSoft = Color(0xFFFBF1D8);
const _cream = Color(0xFFF7F5F0);
const _slate = Color(0xFF5F6B7A);
const _border = Color(0xFFE3E0D8);
const _green = Color(0xFF1D9E75);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ComparisonViewModel>().loadBrands();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ComparisonViewModel>();

    return Scaffold(
      backgroundColor: _cream,
      body: Column(
        children: [
          const _Header(),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _contenido(vm),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenido(ComparisonViewModel vm) {
    if (vm.brandsStatus == LoadStatus.loading) {
      return const Center(child: CircularProgressIndicator(color: _navy));
    }
    if (vm.brandsStatus == LoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            "Error al cargar marcas:\n${vm.errorMessage}",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Row(
          children: const [
            SizedBox(
              width: 5,
              height: 5,
              child: DecoratedBox(decoration: BoxDecoration(color: _gold)),
            ),
            SizedBox(width: 8),
            Text(
              "MENOS DUDAS. MEJORES DECISIONES.",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
                color: _gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: _navy,
              letterSpacing: -1,
            ),
            children: const [
              TextSpan(text: "Elige bien.\nCompara con\ncriterio"),
              TextSpan(text: ".", style: TextStyle(color: _gold)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Dos teléfonos. Tus prioridades. Encuentra el que mejor se adapta a ti, con una comparación clara y objetiva.",
          style: TextStyle(fontSize: 14, color: _slate, height: 1.5),
        ),
        const SizedBox(height: 24),
        const Divider(height: 1, color: _border),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: _Pasos(activo: vm.readyToCompare ? 1 : 0),
        ),
        const Divider(height: 1, color: _border),
        const SizedBox(height: 20),
        _PhoneCard(
          slotA: true,
          letra: "A",
          titulo: "Teléfono A",
          subtitulo: "Tu primera opción",
          rellena: true,
          selectedLabel: vm.brandA != null ? "${vm.brandA} ${vm.modelA}" : null,
          suggestions: vm.suggestionsA,
          status: vm.searchStatusA,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _border),
              ),
              child: const Text(
                "VS",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _navy),
              ),
            ),
          ),
        ),
        _PhoneCard(
          slotA: false,
          letra: "B",
          titulo: "Teléfono B",
          subtitulo: "La alternativa",
          rellena: false,
          selectedLabel: vm.brandB != null ? "${vm.brandB} ${vm.modelB}" : null,
          suggestions: vm.suggestionsB,
          status: vm.searchStatusB,
        ),
        const SizedBox(height: 16),
        if (vm.loadingStatus == LoadStatus.loading)
          const Center(child: CircularProgressIndicator(color: _navy)),
        if (vm.loadingStatus == LoadStatus.error)
          Text("Error: ${vm.errorMessage}", style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 8),
        SizedBox(
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: _navyDark,
              disabledBackgroundColor: _border,
              disabledForegroundColor: _slate,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.4),
            ),
            onPressed: vm.readyToCompare
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ComparisonScreen()),
                  )
                : null,
            child: const Text("Comparar teléfonos"),
          ),
        ),
        const SizedBox(height: 8),
                OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: _navy,
            side: const BorderSide(color: _navy),
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RutaJuegoScreen()),
          ),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Ruta juego'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HolaMundoScreen()),
          ),
          child: const Text("Ver Hola Mundo (prueba)", style: TextStyle(color: _slate)),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navy, _navyDark],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset("assets/logo.png", width: 42, height: 42, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Comparador",
                          style: TextStyle(
                            color: _cream,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          "DE TELÉFONOS",
                          style: TextStyle(
                            color: Color(0xFFB8BFCC),
                            fontSize: 10,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await AuthService().logout();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded, color: Color(0xFFB8BFCC)),
                    tooltip: 'Cerrar sesión',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pasos extends StatelessWidget {
  final int activo;
  const _Pasos({required this.activo});

  @override
  Widget build(BuildContext context) {
    final nombres = ["Selecciona", "Compara", "Decide"];
    final items = <Widget>[];
    for (int k = 0; k < 3; k++) {
      final on = k == activo;
      items.add(
        Expanded(
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? _navy : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: on ? _navy : _border),
                ),
                child: Text(
                  "0${k + 1}",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: on ? _cream : _slate,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  nombres[k],
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    color: on ? _navy : _slate,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      if (k < 2) {
        items.add(Container(width: 12, height: 1, color: _border));
      }
    }
    return Row(children: items);
  }
}

class _PhoneCard extends StatefulWidget {
  final bool slotA;
  final String letra;
  final String titulo;
  final String subtitulo;
  final bool rellena;
  final String? selectedLabel;
  final List<String> suggestions;
  final LoadStatus status;

  const _PhoneCard({
    required this.slotA,
    required this.letra,
    required this.titulo,
    required this.subtitulo,
    required this.rellena,
    required this.selectedLabel,
    required this.suggestions,
    required this.status,
  });

  @override
  State<_PhoneCard> createState() => _PhoneCardState();
}

class _PhoneCardState extends State<_PhoneCard> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<ComparisonViewModel>().searchPhones(value, slotA: widget.slotA);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final seleccionado = widget.selectedLabel != null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(color: Color(0x141B2A4A), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.rellena ? _navy : _goldSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: widget.rellena ? _navy : _gold),
                  ),
                  child: Text(
                    widget.letra,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: widget.rellena ? _cream : _gold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.titulo,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _navy),
                  ),
                ),
                Text(widget.subtitulo, style: const TextStyle(fontSize: 12, color: _slate)),
              ],
            ),
          ),
          const Divider(height: 1, color: _border),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 90,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF1EEE6), Color(0xFFE2DDD0)],
                    ),
                  ),
                  child: const Icon(Icons.smartphone, size: 54, color: _navy),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Buscar teléfono",
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _navy),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _controller,
                        onChanged: _onChanged,
                        style: const TextStyle(fontSize: 14, color: _navy),
                        decoration: InputDecoration(
                          hintText: "Ej: iPhone 15, Galaxy S24",
                          hintStyle: const TextStyle(fontSize: 13, color: _slate),
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(Icons.search, size: 18, color: _slate),
                          suffixIcon: widget.status == LoadStatus.loading
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: _navy),
                                  ),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: _border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: _border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: _navy, width: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (seleccionado) ...[
                        Text(
                          widget.selectedLabel!,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _navy),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: const [
                            Icon(Icons.circle, size: 7, color: _green),
                            SizedBox(width: 6),
                            Text("Listo para comparar", style: TextStyle(fontSize: 11, color: _green)),
                          ],
                        ),
                      ] else
                        const Text(
                          "Escribe al menos 3 letras",
                          style: TextStyle(fontSize: 11, color: _slate),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.suggestions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, color: _border),
                  itemBuilder: (context, i) {
                    final s = widget.suggestions[i];
                    return ListTile(
                      dense: true,
                      title: Text(s, style: const TextStyle(fontSize: 13, color: _navy)),
                      onTap: () {
                        _controller.text = s;
                        context.read<ComparisonViewModel>().selectSuggestion(s, slotA: widget.slotA);
                      },
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}