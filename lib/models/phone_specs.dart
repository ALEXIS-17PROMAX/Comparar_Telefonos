/// La API "Mobile Phone Specs Database" devuelve las especificaciones
/// agrupadas en objetos anidados con nombres como "gsmDisplayDetails",
/// "gsmBatteryDetails", etc. Este modelo recorre el JSON de forma
/// genérica (sin asumir cada nombre de campo de antemano), así que
/// muestra automáticamente cualquier categoría que la API traiga.
class SpecSection {
  final String title;
  final Map<String, String> specs;

  SpecSection({required this.title, required this.specs});
}

/// Traducciones amigables para las categorías conocidas de esta API.
const Map<String, String> _sectionTitles = {
  'gsmnetworkdetails': 'Red',
  'gsmlaunchdetails': 'Lanzamiento',
  'gsmbodydetails': 'Cuerpo',
  'gsmdisplaydetails': 'Pantalla',
  'gsmplatformdetails': 'Plataforma',
  'gsmmemorydetails': 'Memoria',
  'gsmmaincameradetails': 'Cámara principal',
  'gsmselfiecameradetails': 'Cámara frontal',
  'gsmsounddetails': 'Sonido',
  'gsmcommsdetails': 'Conectividad',
  'gsmfeaturesdetails': 'Características',
  'gsmbatterydetails': 'Batería',
  'gsmmiscdetails': 'Otros',
  'phonedetails': 'General',
};

String _titleFor(String rawKey) {
  final translated = _sectionTitles[rawKey.toLowerCase()];
  if (translated != null) return translated;
  final spaced = rawKey.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(1)}');
  final clean = spaced.trim();
  return clean.isEmpty ? rawKey : clean[0].toUpperCase() + clean.substring(1);
}

/// Convierte camelCase tipo "networkTechnology" -> "Network Technology"
String _fieldTitleFor(String rawKey) {
  final spaced = rawKey.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(1)}');
  final clean = spaced.trim();
  return clean.isEmpty ? rawKey : clean[0].toUpperCase() + clean.substring(1);
}

class PhoneSpecs {
  final String name;
  final List<SpecSection> sections;

  PhoneSpecs({required this.name, required this.sections});

  factory PhoneSpecs.fromJson(Map<String, dynamic> json) {
    final List<SpecSection> sections = [];
    String name = 'Desconocido';

    json.forEach((key, value) {
      if (value is Map) {
        // phoneDetails trae el nombre del teléfono (marca + modelo), no
        // se muestra como sección normal sino que arma el título.
        if (key.toLowerCase() == 'phonedetails') {
          final brand = (value['brandValue'] ?? '').toString();
          final model = (value['modelValue'] ?? '').toString();
          if (brand.isNotEmpty || model.isNotEmpty) {
            name = '$brand $model'.trim();
          }
          return;
        }
        final Map<String, String> specs = {};
        value.forEach((subKey, subVal) {
          if (subVal == null || subVal.toString().isEmpty) return;
          specs[_fieldTitleFor(subKey.toString())] = subVal.toString();
        });
        if (specs.isNotEmpty) {
          sections.add(SpecSection(title: _titleFor(key), specs: specs));
        }
      }
    });

    return PhoneSpecs(name: name, sections: sections);
  }

  String valueFor(String key) {
    for (final section in sections) {
      if (section.specs.containsKey(key)) return section.specs[key]!;
    }
    return '—';
  }
}
