import 'dart:math' as math;

// Tamaño (en píxeles) de la imagen assets/mapa_cofres.png. Las coordenadas de
// los cofres van de 0 a 1 sobre esa imagen.
const double kMapaAncho = 387;
const double kMapaAlto = 322;

// Estimaciones para calcular tiempos (cámbialas si quieres afinar).
const double kMetrosPorPixel = 7.0; // la isla mide ~2 km de ancho
const double kVelocidad = 7.0; // metros por segundo corriendo
const double kSegundosPorCofre = 4.0; // lo que tardas en abrir un cofre

class Punto {
  final double x; // 0..1
  final double y; // 0..1
  const Punto(this.x, this.y);
}

class RutaPlanner {
  /// Distancia entre dos puntos, en píxeles del mapa de referencia.
  static double dist(Punto a, Punto b) {
    final dx = (a.x - b.x) * kMapaAncho;
    final dy = (a.y - b.y) * kMapaAlto;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Largo total de ir desde [inicio] pasando por [ruta] en orden.
  static double largo(Punto inicio, List<Punto> ruta) {
    var total = 0.0;
    var actual = inicio;
    for (final p in ruta) {
      total += dist(actual, p);
      actual = p;
    }
    return total;
  }

  /// Segundos estimados para recorrer la ruta y abrir todos los cofres.
  static double segundos(Punto inicio, List<Punto> ruta) {
    final metros = largo(inicio, ruta) * kMetrosPorPixel;
    return metros / kVelocidad + ruta.length * kSegundosPorCofre;
  }

  /// Mejora la ruta invirtiendo tramos mientras eso la acorte (2-opt).
  static List<Punto> _dosOpt(Punto inicio, List<Punto> ruta) {
    var mejor = List<Punto>.from(ruta);
    var mejorLargo = largo(inicio, mejor);
    var mejora = true;
    while (mejora) {
      mejora = false;
      for (var i = 0; i < mejor.length - 1; i++) {
        for (var j = i + 1; j < mejor.length; j++) {
          final cand = <Punto>[
            ...mejor.sublist(0, i),
            ...mejor.sublist(i, j + 1).reversed,
            ...mejor.sublist(j + 1),
          ];
          final l = largo(inicio, cand);
          if (l < mejorLargo - 1e-9) {
            mejor = cand;
            mejorLargo = l;
            mejora = true;
          }
        }
      }
    }
    return mejor;
  }

  /// Elige [cantidad] cofres y el orden para abrirlos recorriendo lo menos
  /// posible, empezando en [inicio].
  ///
  /// 1) Va siempre al cofre libre más cercano.
  /// 2) Mejora el orden con 2-opt.
  /// 3) Prueba cambiar cofres elegidos por otros que acorten el camino.
  /// Es una heurística: da muy buenas rutas, pero no garantiza la mejor posible.
  static List<Punto> calcular(Punto inicio, List<Punto> cofres, int cantidad) {
    if (cofres.isEmpty || cantidad <= 0) return [];
    final k = math.min(cantidad, cofres.length);
    final restantes = List<Punto>.from(cofres);
    var ruta = <Punto>[];

    var actual = inicio;
    for (var n = 0; n < k; n++) {
      var mejorI = 0;
      var mejorD = double.infinity;
      for (var i = 0; i < restantes.length; i++) {
        final d = dist(actual, restantes[i]);
        if (d < mejorD) {
          mejorD = d;
          mejorI = i;
        }
      }
      final elegido = restantes.removeAt(mejorI);
      ruta.add(elegido);
      actual = elegido;
    }

    ruta = _dosOpt(inicio, ruta);

    var mejora = true;
    var vueltas = 0;
    while (mejora && vueltas < 20) {
      mejora = false;
      vueltas++;
      var base = largo(inicio, ruta);
      for (var i = 0; i < ruta.length; i++) {
        for (var u = 0; u < restantes.length; u++) {
          final cand = List<Punto>.from(ruta);
          cand[i] = restantes[u];
          final l = largo(inicio, cand);
          if (l < base - 1e-9) {
            final sale = ruta[i];
            ruta = cand;
            restantes[u] = sale;
            base = l;
            mejora = true;
          }
        }
      }
      ruta = _dosOpt(inicio, ruta);
    }
    return ruta;
  }
}

// se uso una heuristica de 3 pasos 

//vecino cercano(nearest neighbor) desde el punto de inicio , vamo siempre al cofre libre mas cercano y reoetimos hasta tener la
//cantidad de cofrs deseaos

//2-op toma el recorrido y prueba invertir tramos del camino si al invertitr el tramo la dostancia total baja se queda el cambio

//intercambio de cofres: para cada cofre elegido prueba cambiarlo por uno no elegido y se queda con el cambio si el camino total se acorta 

// despues vuelve a usar el 2-op esto mejora cuales cofres entran, no solo el orden 