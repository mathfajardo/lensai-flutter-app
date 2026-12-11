import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lensai/espessura_calc.dart';

void main() {
  test('grau zero tem 2,0 mm no centro e na borda', () {
    final e = calcularEspessura(0, 1.50);
    expect(e.centro, 2.0);
    expect(e.borda, 2.0);
  });

  test('lente negativa: borda cresce e índice maior afina', () {
    final e150 = calcularEspessura(-4, 1.50);
    final e167 = calcularEspessura(-4, 1.67);
    expect(e150.centro, 2.0);
    expect(e150.borda, greaterThan(e150.centro));
    expect(e150.borda, greaterThan(e167.borda));
  });

  test('lente positiva tem centro maior que a borda', () {
    final e = calcularEspessura(3, 1.59);
    expect(e.borda, 2.0);
    expect(e.centro, greaterThan(e.borda));
  });

  test('valor bate com a fórmula da sagitta', () {
    final r = 1000 * 0.5 / 4;
    final esperado = 2.0 + r - sqrt(r * r - 32.5 * 32.5);
    expect(calcularEspessura(-4, 1.50).borda, closeTo(esperado, 1e-9));
    expect(esperado, closeTo(6.30, 0.01));
  });
}
