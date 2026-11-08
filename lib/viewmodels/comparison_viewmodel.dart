import 'package:flutter/foundation.dart';
import '../models/phone_specs.dart';
import '../services/phone_specs_service.dart';

enum LoadStatus { idle, loading, error }

/// Palabras clave de familias de modelos conocidas, mapeadas a un pedazo
/// (en minúsculas) del nombre de marca tal como lo devuelve la API.
/// Así "iphone" encuentra "Apple" sin que el usuario tenga que saberlo.
const Map<String, String> _familyToBrand = {
  'iphone': 'apple',
  'ipad': 'apple',
  'galaxy': 'samsung',
  'pixel': 'google',
  'redmi': 'xiaomi',
  'poco': 'poco',
  'mate': 'huawei',
  'nova': 'huawei',
  'honor': 'honor',
  'reno': 'oppo',
  'find x': 'oppo',
  'moto': 'motorola',
  'nord': 'oneplus',
  'oneplus': 'oneplus',
  'zenfone': 'asus',
  'rog phone': 'asus',
  'nokia': 'nokia',
  'vivo': 'vivo',
  'realme': 'realme',
};

class ComparisonViewModel extends ChangeNotifier {
  final PhoneSpecsService _service = PhoneSpecsService();
  final Map<String, List<String>> _modelsCache = {};

  List<String> brands = [];
  LoadStatus brandsStatus = LoadStatus.idle;
  String? errorMessage;

  // --- Teléfono A ---
  List<String> suggestionsA = [];
  LoadStatus searchStatusA = LoadStatus.idle;
  String? brandA;
  String? modelA;
  PhoneSpecs? phoneA;

  // --- Teléfono B ---
  List<String> suggestionsB = [];
  LoadStatus searchStatusB = LoadStatus.idle;
  String? brandB;
  String? modelB;
  PhoneSpecs? phoneB;

  LoadStatus loadingStatus = LoadStatus.idle;

  Future<void> loadBrands() async {
    // 🛡️ GUARDA: Si las marcas ya están cargadas o hay una petición activa, frena para evitar el error 429
    if (brands.isNotEmpty || brandsStatus == LoadStatus.loading) return;

    brandsStatus = LoadStatus.loading;
    errorMessage = null; // Limpia errores anteriores
    notifyListeners();

    try {
      brands = await _service.getBrands();
      brandsStatus = LoadStatus.idle;
    } catch (e) {
      brandsStatus = LoadStatus.error;
      errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<List<String>> _modelsFor(String brand) async {
    if (_modelsCache.containsKey(brand)) return _modelsCache[brand]!;
    final models = await _service.getModels(brand);
    _modelsCache[brand] = models;
    return models;
  }

  /// Busca el teléfono por texto libre: adivina la marca (por palabra clave
  /// conocida o por coincidencia directa con una marca de la lista) y
  /// filtra sus modelos por lo que el usuario escribió.
  Future<void> searchPhones(String query, {required bool slotA}) async {
    final q = query.trim().toLowerCase();
    if (q.length < 3) {
      _setSuggestions(slotA, [], LoadStatus.idle);
      return;
    }

    errorMessage = null; // Limpia mensaje de error al realizar una nueva búsqueda
    _setSuggestions(slotA, [], LoadStatus.loading);

    try {
      String? brandHit;

      // 1) ¿Coincide con una familia conocida? (iphone -> apple, etc.)
      for (final entry in _familyToBrand.entries) {
        if (q.contains(entry.key)) {
          brandHit = brands.firstWhere(
            (b) => b.toLowerCase().contains(entry.value),
            orElse: () => '',
          );
          if (brandHit.isNotEmpty) break;
        }
      }

      // 2) Si no, ¿el texto coincide directo con el nombre de una marca?
      if (brandHit == null || brandHit.isEmpty) {
        final direct = brands.where((b) => b.toLowerCase().contains(q)).toList();
        if (direct.length == 1) brandHit = direct.first;
      }

      if (brandHit == null || brandHit.isEmpty) {
        _setSuggestions(slotA, [], LoadStatus.idle);
        errorMessage = 'Sigue escribiendo o incluye la marca (ej. "Samsung Galaxy S23").';
        notifyListeners();
        return;
      }

      final models = await _modelsFor(brandHit);
      var filtered = models.where((m) => m.toLowerCase().contains(q)).toList();
      if (filtered.isEmpty) filtered = models; // el usuario ya acotó por marca

      final results = filtered.take(30).map((m) => '$brandHit — $m').toList();
      _setSuggestions(slotA, results, LoadStatus.idle);
    } catch (e) {
      errorMessage = e.toString();
      _setSuggestions(slotA, [], LoadStatus.error);
    }
  }

  void _setSuggestions(bool slotA, List<String> list, LoadStatus status) {
    if (slotA) {
      suggestionsA = list;
      searchStatusA = status;
    } else {
      suggestionsB = list;
      searchStatusB = status;
    }
    notifyListeners();
  }

  /// El usuario tocó una sugerencia con formato "Marca — Modelo".
  Future<void> selectSuggestion(String suggestion, {required bool slotA}) async {
    final parts = suggestion.split(' — ');
    if (parts.length != 2) return;
    final brand = parts[0];
    final model = parts[1];

    errorMessage = null; // Limpia mensajes de error
    loadingStatus = LoadStatus.loading;
    if (slotA) {
      brandA = brand;
      modelA = model;
      suggestionsA = [];
    } else {
      brandB = brand;
      modelB = model;
      suggestionsB = [];
    }
    notifyListeners();

    try {
      final specs = await _service.getSpecs(brand, model);
      if (slotA) {
        phoneA = specs;
      } else {
        phoneB = specs;
      }
      loadingStatus = LoadStatus.idle;
    } catch (e) {
      loadingStatus = LoadStatus.error;
      errorMessage = e.toString();
    }
    notifyListeners();
  }

  bool get readyToCompare => phoneA != null && phoneB != null;

  /// Método para limpiar los datos seleccionados al cerrar sesión
  void reset() {
    brandA = null;
    modelA = null;
    phoneA = null;
    brandB = null;
    modelB = null;
    phoneB = null;
    suggestionsA.clear();
    suggestionsB.clear();
    errorMessage = null;
    loadingStatus = LoadStatus.idle;
    searchStatusA = LoadStatus.idle;
    searchStatusB = LoadStatus.idle;
    notifyListeners();
  }
}