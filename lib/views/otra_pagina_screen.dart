import 'package:flutter/material.dart';

class OtraPaginaScreen extends StatelessWidget {
  const OtraPaginaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand, // el Stack ocupa toda la pantalla
        children: [
          // CAPA 1 (al fondo): la imagen
          Image.asset(
            "assets/JOKER.jpg",
            fit: BoxFit.cover,
          ),

          // CAPA 2: degradado oscuro abajo para que el texto se lea
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xCC000000)],
              ),
            ),
          ),

          // CAPA 3: boton de regresar arriba a la izquierda
          Positioned(
            top: 40,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // CAPA 4: insignia arriba a la derecha
          Positioned(
            top: 48,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFC9A227),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "PROMAX",
                style: TextStyle(fontWeight: FontWeight.w800, color: Colors.black),
              ),
            ),
          ),

          // CAPA 5: texto abajo
          const Positioned(
            left: 24,
            right: 24,
            bottom: 48,
            child: Text(
              "Bienvenido a la pagina PROMAX",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}