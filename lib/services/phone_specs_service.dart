import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone_specs.dart';

class PhoneSpecsService {
  static const String _host = 'mobile-phone-specs-database.p.rapidapi.com';
  static const String baseUrl = 'https://$_host';
  // Pon aquí tu clave de RapidAPI. Sin ella, la app usa los datos de ejemplo sin conexión.
  static const String apiKey = 'TU_API_KEY';

  Map<String, String> get _headers => {
        'X-RapidAPI-Key': apiKey,
        'X-RapidAPI-Host': _host,
      };

  /// Primero busca en la memoria del dispositivo. Solo si no está guardado
  /// llama a la API, y guarda la respuesta para la próxima vez.
  Future<String> _getBody(String path, String cacheKey) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(cacheKey);
    if (cached != null) return cached;

    final response = await http.get(Uri.parse('$baseUrl$path'), headers: _headers);

    if (response.statusCode == 429) {
      throw Exception('Se alcanzó el límite de peticiones del plan gratuito.');
    }
    if (response.statusCode != 200) {
      throw Exception('Error al consultar la API (código ${response.statusCode})');
    }

    await prefs.setString(cacheKey, response.body);
    return response.body;
  }

  List<String> _parseNameList(dynamic decoded) {
    List<dynamic> raw;
    if (decoded is List) {
      raw = decoded;
    } else if (decoded is Map && decoded.values.any((v) => v is List)) {
      raw = decoded.values.firstWhere((v) => v is List) as List;
    } else {
      return [];
    }

    return raw.map((item) {
      if (item is String) return item;
      if (item is Map) {
        for (final key in ['brandValue', 'modelValue', 'name', 'value', 'brand', 'model']) {
          if (item[key] != null && item[key].toString().isNotEmpty) {
            return item[key].toString();
          }
        }
      }
      return item.toString();
    }).where((s) => s.isNotEmpty).toSet().toList()
      ..sort();
  }

  // ---------- Datos de respaldo (modo sin conexión) ----------

  Map<String, Map<String, dynamic>>? _offlineBrand(String brand) {
    for (final e in _offlinePhones.entries) {
      if (e.key.toLowerCase() == brand.toLowerCase()) return e.value;
    }
    return null;
  }

  Future<List<String>> getBrands() async {
    try {
      final body = await _getBody('/gsm/all-brands', 'cache_brands');
      return _parseNameList(jsonDecode(body));
    } catch (_) {
      return _offlinePhones.keys.toList()..sort();
    }
  }

  Future<List<String>> getModels(String brand) async {
    try {
      final body = await _getBody(
        '/gsm/get-models-by-brandname/${Uri.encodeComponent(brand)}',
        'cache_models_$brand',
      );
      return _parseNameList(jsonDecode(body));
    } catch (e) {
      final local = _offlineBrand(brand);
      if (local != null) return local.keys.toList()..sort();
      rethrow;
    }
  }

  Future<PhoneSpecs> getSpecs(String brand, String model) async {
    try {
      final body = await _getBody(
        '/gsm/get-specifications-by-brandname-modelname/${Uri.encodeComponent(brand)}/${Uri.encodeComponent(model)}',
        'cache_specs_${brand}_$model',
      );
      final Map<String, dynamic> data = jsonDecode(body);
      return PhoneSpecs.fromJson(data);
    } catch (e) {
      final local = _offlineBrand(brand)?[model];
      if (local != null) return PhoneSpecs.fromJson(local);
      rethrow;
    }
  }
}

// Teléfonos de ejemplo para cuando la API no responde. Los valores son
// aproximados (escritos de memoria, no vienen de la API): verifícalos
// antes de presentarlos como datos oficiales.
Map<String, dynamic> _phone({
  required String brand,
  required String model,
  required String announced,
  required String size,
  required String refresh,
  required String chipset,
  required String ram,
  required String storage,
  required String battery,
  required String camera,
}) {
  return {
    "phoneDetails": {"brandValue": brand, "modelValue": model},
    "aviso": {"nota": "Datos de ejemplo (modo sin conexión), no vienen de la API en vivo."},
    "gsmLaunchDetails": {"launchAnnounced": announced, "launchStatus": "Available"},
    "gsmDisplayDetails": {"displaySize": size, "displayRefreshRate": refresh},
    "gsmPlatformDetails": {"platformChipset": chipset},
    "gsmMemoryDetails": {"memoryRam": ram, "memoryStorage": storage},
    "gsmBatteryDetails": {"batteryCapacity": battery},
    "gsmMainCameraDetails": {"mainCameraResolution": camera},
  };
}

// Cada fila: modelo, fecha, pantalla, Hz, chip, RAM, almacenamiento, bateria, camara
Map<String, Map<String, dynamic>> _marca(String brand, List<List<String>> filas) {
  return {
    for (final r in filas)
      r[0]: _phone(
        brand: brand,
        model: r[0],
        announced: r[1],
        size: r[2],
        refresh: r[3],
        chipset: r[4],
        ram: r[5],
        storage: r[6],
        battery: r[7],
        camera: r[8],
      ),
  };
}

final Map<String, Map<String, Map<String, dynamic>>> _offlinePhones = {
  "Apple": _marca("Apple", [
    ["iPhone 11", "2019, September", "6.1 inches", "60 Hz", "Apple A13 Bionic", "4 GB", "64 / 128 / 256 GB", "3110 mAh", "12 MP"],
    ["iPhone 12", "2020, October", "6.1 inches", "60 Hz", "Apple A14 Bionic", "4 GB", "64 / 128 / 256 GB", "2815 mAh", "12 MP"],
    ["iPhone 13", "2021, September", "6.1 inches", "60 Hz", "Apple A15 Bionic", "4 GB", "128 / 256 / 512 GB", "3240 mAh", "12 MP"],
    ["iPhone 14", "2022, September", "6.1 inches", "60 Hz", "Apple A15 Bionic", "6 GB", "128 / 256 / 512 GB", "3279 mAh", "12 MP"],
    ["iPhone 14 Pro", "2022, September", "6.1 inches", "120 Hz", "Apple A16 Bionic", "6 GB", "128 GB - 1 TB", "3200 mAh", "48 MP"],
    ["iPhone 14 Pro Max", "2022, September", "6.7 inches", "120 Hz", "Apple A16 Bionic", "6 GB", "128 GB - 1 TB", "4323 mAh", "48 MP"],
    ["iPhone 15", "2023, September", "6.1 inches", "60 Hz", "Apple A16 Bionic", "6 GB", "128 / 256 / 512 GB", "3349 mAh", "48 MP"],
    ["iPhone 15 Plus", "2023, September", "6.7 inches", "60 Hz", "Apple A16 Bionic", "6 GB", "128 / 256 / 512 GB", "4383 mAh", "48 MP"],
    ["iPhone 15 Pro", "2023, September", "6.1 inches", "120 Hz", "Apple A17 Pro", "8 GB", "128 GB - 1 TB", "3274 mAh", "48 MP"],
    ["iPhone 15 Pro Max", "2023, September", "6.7 inches", "120 Hz", "Apple A17 Pro", "8 GB", "256 GB - 1 TB", "4441 mAh", "48 MP"],
    ["iPhone 16", "2024, September", "6.1 inches", "60 Hz", "Apple A18", "8 GB", "128 / 256 / 512 GB", "3561 mAh", "48 MP"],
    ["iPhone 16 Pro", "2024, September", "6.3 inches", "120 Hz", "Apple A18 Pro", "8 GB", "128 GB - 1 TB", "3582 mAh", "48 MP"],
    ["iPhone 16 Pro Max", "2024, September", "6.9 inches", "120 Hz", "Apple A18 Pro", "8 GB", "256 GB - 1 TB", "4685 mAh", "48 MP"],
    ["iPhone SE (2022)", "2022, March", "4.7 inches", "60 Hz", "Apple A15 Bionic", "4 GB", "64 / 128 / 256 GB", "2018 mAh", "12 MP"],
  ]),
  "Samsung": _marca("Samsung", [
    ["Galaxy S21", "2021, January", "6.2 inches", "120 Hz", "Exynos 2100 / Snapdragon 888", "8 GB", "128 / 256 GB", "4000 mAh", "12 MP"],
    ["Galaxy S22", "2022, February", "6.1 inches", "120 Hz", "Exynos 2200 / Snapdragon 8 Gen 1", "8 GB", "128 / 256 GB", "3700 mAh", "50 MP"],
    ["Galaxy S23", "2023, February", "6.1 inches", "120 Hz", "Snapdragon 8 Gen 2", "8 GB", "128 / 256 / 512 GB", "3900 mAh", "50 MP"],
    ["Galaxy S23 Ultra", "2023, February", "6.8 inches", "120 Hz", "Snapdragon 8 Gen 2", "8 / 12 GB", "256 GB - 1 TB", "5000 mAh", "200 MP"],
    ["Galaxy S24", "2024, January", "6.2 inches", "120 Hz", "Exynos 2400 / Snapdragon 8 Gen 3", "8 GB", "128 / 256 / 512 GB", "4000 mAh", "50 MP"],
    ["Galaxy S24+", "2024, January", "6.7 inches", "120 Hz", "Exynos 2400 / Snapdragon 8 Gen 3", "12 GB", "256 / 512 GB", "4900 mAh", "50 MP"],
    ["Galaxy S24 Ultra", "2024, January", "6.8 inches", "120 Hz", "Snapdragon 8 Gen 3", "12 GB", "256 GB - 1 TB", "5000 mAh", "200 MP"],
    ["Galaxy S25", "2025, January", "6.2 inches", "120 Hz", "Snapdragon 8 Elite", "12 GB", "128 / 256 / 512 GB", "4000 mAh", "50 MP"],
    ["Galaxy S25 Ultra", "2025, January", "6.9 inches", "120 Hz", "Snapdragon 8 Elite", "12 GB", "256 GB - 1 TB", "5000 mAh", "200 MP"],
    ["Galaxy A15", "2023, December", "6.5 inches", "90 Hz", "Helio G99", "4 / 6 / 8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
    ["Galaxy A34", "2023, March", "6.6 inches", "120 Hz", "Dimensity 1080", "6 / 8 GB", "128 / 256 GB", "5000 mAh", "48 MP"],
    ["Galaxy A54", "2023, March", "6.4 inches", "120 Hz", "Exynos 1380", "6 / 8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
    ["Galaxy Z Flip5", "2023, July", "6.7 inches", "120 Hz", "Snapdragon 8 Gen 2", "8 GB", "256 / 512 GB", "3700 mAh", "12 MP"],
    ["Galaxy Z Fold5", "2023, July", "7.6 inches", "120 Hz", "Snapdragon 8 Gen 2", "12 GB", "256 GB - 1 TB", "4400 mAh", "50 MP"],
  ]),
  "Google": _marca("Google", [
    ["Pixel 6", "2021, October", "6.4 inches", "90 Hz", "Google Tensor", "8 GB", "128 / 256 GB", "4614 mAh", "50 MP"],
    ["Pixel 7", "2022, October", "6.3 inches", "90 Hz", "Google Tensor G2", "8 GB", "128 / 256 GB", "4355 mAh", "50 MP"],
    ["Pixel 7 Pro", "2022, October", "6.7 inches", "120 Hz", "Google Tensor G2", "12 GB", "128 / 256 / 512 GB", "5000 mAh", "50 MP"],
    ["Pixel 8", "2023, October", "6.2 inches", "120 Hz", "Google Tensor G3", "8 GB", "128 / 256 GB", "4575 mAh", "50 MP"],
    ["Pixel 8 Pro", "2023, October", "6.7 inches", "120 Hz", "Google Tensor G3", "12 GB", "128 GB - 1 TB", "5050 mAh", "50 MP"],
    ["Pixel 8a", "2024, May", "6.1 inches", "120 Hz", "Google Tensor G3", "8 GB", "128 / 256 GB", "4492 mAh", "64 MP"],
    ["Pixel 9", "2024, August", "6.3 inches", "120 Hz", "Google Tensor G4", "12 GB", "128 / 256 GB", "4700 mAh", "50 MP"],
    ["Pixel 9 Pro", "2024, August", "6.3 inches", "120 Hz", "Google Tensor G4", "16 GB", "128 GB - 1 TB", "4700 mAh", "50 MP"],
  ]),
  "Xiaomi": _marca("Xiaomi", [
    ["Xiaomi 12", "2021, December", "6.28 inches", "120 Hz", "Snapdragon 8 Gen 1", "8 / 12 GB", "128 / 256 GB", "4500 mAh", "50 MP"],
    ["Xiaomi 13", "2022, December", "6.36 inches", "120 Hz", "Snapdragon 8 Gen 2", "8 / 12 GB", "256 / 512 GB", "4500 mAh", "50 MP"],
    ["Xiaomi 13T Pro", "2023, September", "6.67 inches", "144 Hz", "Dimensity 9200+", "12 / 16 GB", "256 GB - 1 TB", "5000 mAh", "50 MP"],
    ["Xiaomi 14", "2023, October", "6.36 inches", "120 Hz", "Snapdragon 8 Gen 3", "12 GB", "256 / 512 GB", "4610 mAh", "50 MP"],
    ["Xiaomi 14 Ultra", "2024, February", "6.73 inches", "120 Hz", "Snapdragon 8 Gen 3", "16 GB", "512 GB / 1 TB", "5000 mAh", "50 MP"],
    ["Xiaomi 14T", "2024, September", "6.67 inches", "144 Hz", "Dimensity 8300 Ultra", "12 GB", "256 / 512 GB", "5000 mAh", "50 MP"],
    ["Redmi Note 12", "2023, March", "6.67 inches", "120 Hz", "Snapdragon 685", "4 / 6 / 8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
    ["Redmi Note 13", "2023, September", "6.67 inches", "120 Hz", "Dimensity 6080", "6 / 8 GB", "128 / 256 GB", "5000 mAh", "108 MP"],
    ["Redmi Note 13 Pro", "2023, September", "6.67 inches", "120 Hz", "Snapdragon 7s Gen 2", "8 / 12 GB", "128 / 256 / 512 GB", "5100 mAh", "200 MP"],
    ["Redmi 13C", "2023, November", "6.74 inches", "90 Hz", "Helio G85", "4 / 6 / 8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
  ]),
  "OnePlus": _marca("OnePlus", [
    ["OnePlus 11", "2023, January", "6.7 inches", "120 Hz", "Snapdragon 8 Gen 2", "8 / 16 GB", "128 / 256 / 512 GB", "5000 mAh", "50 MP"],
    ["OnePlus 12", "2023, December", "6.82 inches", "120 Hz", "Snapdragon 8 Gen 3", "12 / 16 GB", "256 / 512 GB", "5400 mAh", "50 MP"],
    ["OnePlus 12R", "2024, January", "6.78 inches", "120 Hz", "Snapdragon 8 Gen 2", "8 / 16 GB", "128 / 256 GB", "5500 mAh", "50 MP"],
    ["OnePlus 13", "2024, October", "6.82 inches", "120 Hz", "Snapdragon 8 Elite", "12 / 16 / 24 GB", "256 GB - 1 TB", "6000 mAh", "50 MP"],
    ["OnePlus Nord 3", "2023, July", "6.74 inches", "120 Hz", "Dimensity 9000", "8 / 16 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
    ["OnePlus Nord CE 3 Lite", "2023, April", "6.72 inches", "120 Hz", "Snapdragon 695", "8 GB", "128 / 256 GB", "5000 mAh", "108 MP"],
  ]),
  "Poco": _marca("Poco", [
    ["Poco F5", "2023, March", "6.67 inches", "120 Hz", "Snapdragon 7+ Gen 2", "8 / 12 GB", "256 / 512 GB", "5000 mAh", "64 MP"],
    ["Poco F5 Pro", "2023, May", "6.67 inches", "120 Hz", "Snapdragon 8+ Gen 1", "12 GB", "256 / 512 GB", "5160 mAh", "64 MP"],
    ["Poco F6", "2024, May", "6.67 inches", "120 Hz", "Snapdragon 8s Gen 3", "8 / 12 GB", "256 / 512 GB", "5000 mAh", "50 MP"],
    ["Poco F6 Pro", "2024, May", "6.67 inches", "120 Hz", "Snapdragon 8 Gen 2", "12 / 16 GB", "256 GB - 1 TB", "5000 mAh", "50 MP"],
    ["Poco X6", "2024, January", "6.67 inches", "120 Hz", "Snapdragon 7s Gen 2", "8 / 12 GB", "256 / 512 GB", "5100 mAh", "64 MP"],
    ["Poco X6 Pro", "2024, January", "6.67 inches", "120 Hz", "Dimensity 8300 Ultra", "8 / 12 GB", "256 / 512 GB", "5000 mAh", "64 MP"],
    ["Poco M6 Pro", "2023, December", "6.79 inches", "90 Hz", "Snapdragon 4 Gen 2", "6 / 8 / 12 GB", "128 / 256 / 512 GB", "5000 mAh", "50 MP"],
    ["Poco C65", "2023, November", "6.74 inches", "90 Hz", "Helio G85", "4 / 6 / 8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
  ]),
  "Motorola": _marca("Motorola", [
    ["Moto G54", "2023, September", "6.5 inches", "120 Hz", "Dimensity 7020", "8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
    ["Moto G84", "2023, September", "6.5 inches", "120 Hz", "Snapdragon 695", "12 GB", "256 GB", "5000 mAh", "50 MP"],
    ["Edge 40", "2023, April", "6.55 inches", "144 Hz", "Dimensity 8020", "8 GB", "256 GB", "4400 mAh", "50 MP"],
    ["Razr 40 Ultra", "2023, June", "6.9 inches", "165 Hz", "Snapdragon 8+ Gen 1", "8 GB", "256 / 512 GB", "3800 mAh", "12 MP"],
  ]),
  "Huawei": _marca("Huawei", [
    ["P60 Pro", "2023, March", "6.67 inches", "120 Hz", "Snapdragon 8+ Gen 1", "8 / 12 GB", "256 / 512 GB", "4815 mAh", "48 MP"],
    ["Mate 60 Pro", "2023, August", "6.82 inches", "120 Hz", "Kirin 9000S", "12 GB", "256 GB - 1 TB", "5000 mAh", "50 MP"],
  ]),
  "Honor": _marca("Honor", [
    ["Honor 90", "2023, May", "6.7 inches", "120 Hz", "Snapdragon 7 Gen 1 Accelerated", "8 / 12 GB", "256 / 512 GB", "5000 mAh", "200 MP"],
    ["Magic6 Pro", "2024, January", "6.8 inches", "120 Hz", "Snapdragon 8 Gen 3", "12 GB", "256 GB - 1 TB", "5600 mAh", "50 MP"],
  ]),
  "Oppo": _marca("Oppo", [
    ["Reno11", "2023, November", "6.7 inches", "120 Hz", "Dimensity 8200", "8 / 12 GB", "256 / 512 GB", "5000 mAh", "50 MP"],
    ["Find X7 Ultra", "2024, January", "6.82 inches", "120 Hz", "Snapdragon 8 Gen 3", "12 / 16 GB", "256 GB - 1 TB", "5000 mAh", "50 MP"],
  ]),
  "Realme": _marca("Realme", [
    ["Realme 11 Pro+", "2023, June", "6.7 inches", "120 Hz", "Dimensity 7050", "8 / 12 GB", "256 / 512 GB", "5000 mAh", "200 MP"],
    ["Realme GT 5", "2023, August", "6.74 inches", "144 Hz", "Snapdragon 8 Gen 2", "12 / 16 GB", "256 GB - 1 TB", "5240 mAh", "50 MP"],
  ]),
  "Vivo": _marca("Vivo", [
    ["Vivo V29", "2023, August", "6.78 inches", "120 Hz", "Snapdragon 778G", "8 / 12 GB", "128 / 256 / 512 GB", "4600 mAh", "50 MP"],
    ["Vivo X100 Pro", "2023, November", "6.78 inches", "120 Hz", "Dimensity 9300", "12 / 16 GB", "256 GB - 1 TB", "5400 mAh", "50 MP"],
  ]),
  "Nokia": _marca("Nokia", [
    ["Nokia G42 5G", "2023, July", "6.56 inches", "90 Hz", "Snapdragon 480+", "4 / 6 / 8 GB", "128 / 256 GB", "5000 mAh", "50 MP"],
  ]),
  "Asus": _marca("Asus", [
    ["Zenfone 10", "2023, July", "5.92 inches", "144 Hz", "Snapdragon 8 Gen 2", "8 / 16 GB", "128 GB - 512 GB", "4300 mAh", "50 MP"],
    ["ROG Phone 8", "2024, January", "6.78 inches", "165 Hz", "Snapdragon 8 Gen 3", "12 / 16 / 24 GB", "256 / 512 GB", "5500 mAh", "50 MP"],
  ]),
};