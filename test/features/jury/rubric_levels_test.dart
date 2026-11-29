import 'package:campusvote_flutter/features/jury/domain/rubric_levels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('un máximo de 5 queda en 5, 3, 2 y 0', () {
    final levels = parseRubricLevels(
      'Excelente (5 pts): Se comunica con total claridad.\n'
      'Bueno (3 pts): Presenta algunas pausas.\n'
      'Requiere mejora (2 pts): Tiene dificultades.\n'
      'No aceptable (0 pts): No logra expresar sus ideas.',
      5,
    );
    expect(levels?.map((level) => level.points).toList(), [5, 3, 2, 0]);
    expect(levels?.first.text, 'Se comunica con total claridad.');
  });

  test('un párrafo suelto sigue siendo una casilla', () {
    expect(parseRubricLevels('Expone con claridad.', 5), isNull);
  });
}
