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

  test('el rótulo del panel incluye el umbral', () {
    const excelente = RubricLevel(
      label: 'Excelente',
      points: 10,
      text: '',
      minThreshold: 3,
    );
    const cero = RubricLevel(label: 'No aceptable', points: 0, text: '');
    expect(excelente.heading, '10 para >3 pts — Excelente');
    expect(cero.heading, '0 pts — No aceptable');
  });

  test('los niveles guardados mandan sobre el texto viejo', () {
    final levels = choiceLevels(
      saved: const [
        RubricLevel(label: 'Bueno', points: 7, text: 'Adecuada', position: 2, minThreshold: 2),
        RubricLevel(label: 'Excelente', points: 10, text: 'Clara', position: 1, minThreshold: 3),
      ],
      description: 'Excelente (5 pts): texto viejo',
      maxPoints: 10,
    );
    expect(levels?.map((level) => level.points).toList(), [10, 7]);
  });

  test('un párrafo suelto sigue siendo una casilla', () {
    expect(parseRubricLevels('Expone con claridad.', 5), isNull);
  });
}
