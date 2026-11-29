/// Un nivel tal como lo guardó el panel: etiqueta, puntaje y, si existe, umbral.
class RubricLevel {
  const RubricLevel({
    this.id,
    required this.label,
    required this.points,
    required this.text,
    this.minThreshold,
    this.position = 0,
  });

  final String? id;
  final String label;
  final double points;
  final String text;
  final double? minThreshold;
  final int position;

  /// El mismo rótulo de la columna del panel: «10 para >3 pts — Excelente».
  String get heading {
    final pts = formatRubricPoints(points);
    if (minThreshold == null) return '$pts pts — $label';
    return '$pts para >${formatRubricPoints(minThreshold!)} pts — $label';
  }
}

const _levelShares = <(String, int)>[
  ('Excelente', 5),
  ('Bueno', 3),
  ('Requiere mejora', 2),
  ('No aceptable', 0),
];

final _levelLine = RegExp(
  r'^(Excelente|Bueno|Requiere mejora|No aceptable) \([^)]*\): (.*)$',
);

/// Puntos del nivel a partir del máximo del criterio (Excelente).
double rubricLevelPoints(double maxPoints, int share) {
  if (share <= 0 || !maxPoints.isFinite) return 0;
  return (maxPoints * share / 5 * 100).round() / 100;
}

String formatRubricPoints(double points) {
  if (points % 1 == 0) return points.toStringAsFixed(0);
  var text = points.toStringAsFixed(2);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  return text.endsWith('.') ? text.substring(0, text.length - 1) : text;
}

/// Lee las cuatro celdas si la descripción se guardó como matriz.
/// Un párrafo suelto devuelve null y la hoja sigue siendo una casilla.
List<RubricLevel>? parseRubricLevels(String? description, double maxPoints) {
  if (description == null || description.trim().isEmpty) return null;
  final texts = <String, String>{};
  for (final raw in description.split('\n')) {
    final match = _levelLine.firstMatch(raw.trim());
    if (match == null) continue;
    texts[match.group(1)!] = match.group(2)!.trim();
  }
  if (texts.isEmpty) return null;
  return [
    for (final level in _levelShares)
      RubricLevel(
        label: level.$1,
        points: rubricLevelPoints(maxPoints, level.$2),
        text: texts[level.$1] ?? '',
      ),
  ];
}

bool sameRubricPoints(double? a, double b) =>
    a != null && (a - b).abs() < 0.001;

/// Niveles que ve el jurado. Si el criterio ya trae los del panel, esos mandan.
/// Si no, se leen las líneas viejas de la descripción.
List<RubricLevel>? choiceLevels({
  required List<RubricLevel> saved,
  required String? description,
  required double maxPoints,
}) {
  final ready = saved.where((level) => level.label.trim().isNotEmpty).toList()
    ..sort((a, b) => a.position.compareTo(b.position));
  if (ready.length >= 2) return ready;
  return parseRubricLevels(description, maxPoints);
}
