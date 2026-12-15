import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'cena_pronta.dart';

enum Cena {
  otica('otica.png'),
  cidadeNoite('cidade_noite.jpeg'),
  estrada('estrada.png'),
  agua('agua.jpeg'),
  escritorio('escritorio.jpg');

  const Cena(this.arquivo);

  final String arquivo;
}

final _imagens = <Cena, ui.Image>{};

Future<void> carregarCenas() async {
  for (final cena in Cena.values) {
    final dados = await rootBundle.load('assets/cenas/${cena.arquivo}');
    final codec = await ui.instantiateImageCodec(dados.buffer.asUint8List());
    _imagens[cena] = (await codec.getNextFrame()).image;
    codec.dispose();
  }
}

void desenharCena(Cena cena, Canvas canvas, Size size) =>
    desenhoDaFoto(_imagens[cena]!)(canvas, size);

Offset pontoDaCena(Cena cena, Offset relativo, Size tela) {
  final imagem = _imagens[cena]!;
  final recorte = recorteCover(
      Size(imagem.width.toDouble(), imagem.height.toDouble()), tela);
  final ponto =
      Offset(relativo.dx * imagem.width, relativo.dy * imagem.height);
  return (ponto - recorte.topLeft) * (tela.width / recorte.width);
}
