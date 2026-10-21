import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'otra_pagina_screen.dart';

class HolaMundoScreen extends StatefulWidget {
  const HolaMundoScreen({super.key});

  @override
  State<HolaMundoScreen> createState() => _HolaMundoScreenState();
}

class _HolaMundoScreenState extends State<HolaMundoScreen> {
  
  static const int _intervaloMs = 50;

  final _rnd = Random();
  final _caja = TextEditingController(text: "Hola Mundo");
  Timer? _timerFondo;

  Color _fondo = Colors.white; // color de fondo actual
  String _texto = "Hola Mundo"; // texto aplicado (el que se muestra con contorno)
  bool _estiloIos = false; // false = estilo Android, true = estilo iOS
  final String _name = "Mundo";

  @override
  void initState() {
    super.initState();
    _timerFondo = Timer.periodic(const Duration(milliseconds: _intervaloMs), (_) {
      setState(() => _fondo = _colorAleatorio());
    });
  }

  @override
  void dispose() {
    _timerFondo?.cancel();
    _caja.dispose();
    super.dispose();
  }

  // Color aleatorio con saturacion y brillo parecidos 
  Color _colorAleatorio() {
    return HSLColor.fromAHSL(1.0, _rnd.nextDouble() * 360, 0.65, 0.72).toColor();
  }

  void _mostrarAlerta() {
    showDialog(
      context: context,
      builder: (ctx) {
        if (_estiloIos) {
          return CupertinoAlertDialog(
            title: const Text("Alerta"),
            content: const Text("Esta es una alerta estilo iOS"),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Aceptar"),
              ),
            ],
          );
        }
        return AlertDialog(
          title: const Text("Alerta"),
          content: const Text("Esta es una alerta estilo Android"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Aceptar"),
            ),
          ],
        );
      },
    );
  }

  // Texto con contorno negro y relleno blanco
  Widget _textoConContorno(String t) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          t,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5
              ..color = Colors.black,
          ),
        ),
        Text(
          t,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MI APLICACION")),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: _fondo,
        width: double.infinity,
        height: double.infinity,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight - 48),
                  child: IntrinsicHeight(
                    child: Column(
                      // SpaceBetween: bloque 1 arriba, bloque 2 en medio, bloque 3 abajo
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // ---- BLOQUE 1 (arriba) ----
                        Text(
                          "Hola $_name",
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1B2A4A),
                          ),
                        ),

                        // ---- BLOQUE 2 (en medio): imagen + texto con contorno ----
                        Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                "assets/logo.png",
                                height: 200,
                                width: 200,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _textoConContorno(_texto),
                          ],
                        ),

                        // ---- BLOQUE 3 (abajo): controles ----
                        Column(
                          children: [
                            TextField(
                              controller: _caja,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                hintText: "Escribe aqui...",
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                // Copia lo escrito al texto con contorno
                                onPressed: () => setState(() => _texto = _caja.text),
                                child: const Text("Cambiar"),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("Estilo iOS"),
                                Switch(
                                  value: _estiloIos,
                                  onChanged: (v) => setState(() => _estiloIos = v),
                                ),
                                OutlinedButton(
                                  onPressed: _mostrarAlerta,
                                  child: const Text("Mostrar alerta"),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: FilledButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const OtraPaginaScreen(),
                                  ),
                                ),
                                child: const Text(
                                  "PRESIONA PARA OTRA PAGINA PROMAX",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}