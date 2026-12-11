import 'dart:math';

const double diametroLenteMm = 65;
const double espessuraMinimaMm = 2.0;

class Espessura {
  final double centro;
  final double borda;

  const Espessura(this.centro, this.borda);
}

double sagitta(double grau, double indice) {
  if (grau == 0) return 0;
  final raio = 1000 * (indice - 1) / grau.abs();
  const h = diametroLenteMm / 2;
  if (raio <= h) return raio;
  return raio - sqrt(raio * raio - h * h);
}

Espessura calcularEspessura(double grau, double indice) {
  final sag = sagitta(grau, indice);
  if (grau > 0) {
    return Espessura(espessuraMinimaMm + sag, espessuraMinimaMm);
  }
  return Espessura(espessuraMinimaMm, espessuraMinimaMm + sag);
}
